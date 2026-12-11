"""Minimal Streamlit UI: profile, ranked results, refinement and grounded Q&A."""

import os
from pathlib import Path

import streamlit as st

from funding.config import DEFAULT_CONFIG, Settings
from funding.generation import Generator
from funding.matching import evaluate, recommendations, refine, retrieve
from funding.qa import answer
from funding.questionnaire import followup_questions, general_questions, profile_answers
from funding.services import search_services, store_open


def main():
    st.set_page_config(page_title="Funding discovery", layout="wide")
    st.title("Funding discovery")
    st.caption("Semantic recommendations and provisional eligibility assessments from extracted official sources.")
    settings = Settings.load(Path(os.getenv("FUNDING_CONFIG", str(DEFAULT_CONFIG))))
    if "questionnaire" not in st.session_state:
        with store_open(settings) as store:
            st.session_state.questionnaire = store.questionnaire()
    questionnaire = st.session_state.questionnaire
    if questionnaire["unmapped"]:
        st.caption(f"{len(questionnaire['unmapped'])} extracted conditions have no generated question; those may remain unresolved.")

    with st.form("profile"):
        description = st.text_area("Describe your organization, current work, past projects and funding interests", height=140)
        st.subheader("Organization and project questions")
        st.caption("Answer in your own words. Leave unknown or inapplicable answers blank.")
        answers = {q["id"]: st.text_input(q["question"], key=f"general_{q['id']}") for q in general_questions(questionnaire, settings)}
        submitted = st.form_submit_button("Find funding opportunities")
    if submitted:
        if not description.strip():
            st.warning("Enter a description to search for relevant opportunities.")
        else:
            profile = {"description": description, "answers": profile_answers(questionnaire, answers)}
            with st.spinner("Retrieving opportunities and checking eligibility…"), search_services(settings) as (store, embedder, decision):
                results = evaluate(retrieve(store, embedder, description, settings.top_k), profile, decision, settings)
            st.session_state.update(results=results, description=description, answers=answers,
                                    attempted=set(answers), round=0, qa_history={})

    if "results" not in st.session_state:
        return
    results = st.session_state.results
    st.caption("Results reflect the last submitted profile. Submit again to apply changes above.")
    st.subheader("Refine eligibility (optional)")
    questions = followup_questions(questionnaire, results, st.session_state.attempted, settings.followup_questions)
    if questions:
        with st.form(f"refine_{st.session_state.round}"):
            additional = {q["id"]: st.text_input(f"{q['question']} ({len(q['affected_records'])} unresolved candidates)",
                                                  key=f"refine_{st.session_state.round}_{q['id']}") for q in questions}
            if st.form_submit_button("Apply answers / skip blanks"):
                combined = {**st.session_state.answers, **additional}
                answered = [q for q in questions if additional[q["id"]].strip()]
                if answered:
                    profile = {"description": st.session_state.description,
                               "answers": profile_answers(questionnaire, combined)}
                    with st.spinner("Reassessing affected opportunities…"), search_services(settings) as (_, _, decision):
                        st.session_state.results = refine(results, answered, profile, decision, settings)
                st.session_state.answers = combined
                st.session_state.attempted.update(additional)
                st.session_state.round += 1
                st.rerun()
    else:
        st.caption("No further preprocessed questions are linked to the remaining unresolved conditions.")
    unmatched = {c["id"] for r in results for c in r["conditions"]} - set(questionnaire["conditions"])
    if unmatched:
        st.warning("Some candidate conditions changed or were added since preprocessing. Regenerate the questionnaire to restore their question links.")

    ranked = recommendations(results)
    eligible, uncertain, excluded = st.columns(3)
    eligible.metric("Apparently eligible", sum(r["status"] == "eligible" for r in ranked))
    uncertain.metric("Uncertain", sum(r["status"] == "uncertain" for r in ranked))
    excluded.metric("Excluded", len(results) - len(ranked))
    st.caption("Eligibility is inferred from available evidence, not an official determination. Calls may be closed; verify dates and full rules at the source.")
    if not ranked:
        st.info("No recommendations survived the current eligibility assessment.")
        return
    st.subheader("Ranked opportunities")
    st.dataframe([{"Record": r["id"], "Summary": r["summary"], "Eligibility": "Apparently eligible" if r["status"] == "eligible" else "Uncertain",
                   "Score": round(r["score"], 3), "Semantic": round(r["semantic_score"], 3),
                   "Eligibility score": round(r["eligibility_confidence"], 3)} for r in ranked], hide_index=True)
    by_id = {r["id"]: r for r in ranked}
    selected = st.selectbox("Inspect a recommendation", list(by_id), format_func=lambda i: f"{i}: {by_id[i]['summary'][:100]}")
    record = by_id[selected]
    st.text(record["summary"])
    st.write("Official source:", record["detail_page_url"] or record["source_url"])
    with st.expander("Eligibility decisions and evidence", expanded=True):
        if not record["conditions"]:
            st.write("No extracted eligibility evidence is available.")
        for check in record["conditions"]:
            st.write(f"**{check['status'].replace('_', ' ').capitalize()}** — {max(check['probabilities'].values()):.0%} highest model probability")
            st.text(check["evidence"]["span"])
            st.json({"probabilities": check["probabilities"], "source": check["evidence"]["source"],
                     "covered": check["evidence"].get("covered", [])}, expanded=False)

    st.subheader("Ask about this opportunity")
    history = st.session_state.qa_history.setdefault(selected, [])
    for previous_question, response in history:
        with st.chat_message("user"):
            st.text(previous_question)
        with st.chat_message("assistant"):
            render_answer(response)
    if question := st.chat_input("Ask about eligibility, deadlines, funding, or requirements"):
        with st.spinner("Retrieving and verifying source evidence…"), search_services(settings) as (store, embedder, decision), Generator.open(settings) as generator:
            response = answer(store, embedder, generator, decision, settings, selected, question,
                              previous_question=history[-1][0] if history else "")
        history.append((question, response))
        st.rerun()


def render_answer(response: dict):
    st.text(response["answer"])
    for i, claim in enumerate(response["claims"], 1):
        with st.expander(f"[{i}] {claim['heading'] or 'Source excerpt'}"):
            st.text(claim["quote"])
            if claim["page_start"] is not None:
                st.caption(f"Page {claim['page_start']}")
            st.write(claim["url"])


if __name__ == "__main__":
    main()
