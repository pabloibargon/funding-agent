"""Minimal Streamlit UI: profile, ranked results, refinement and grounded Q&A."""

import logging
import os
from pathlib import Path

import streamlit as st
from crawlstr.ai.decision import DecisionClient
from crawlstr.ai.generation import GenerationClient

from funding.config import DEFAULT_CONFIG, Config
from funding.matching import evaluate
from funding.qa import ABSTENTION, PARTIAL, Answer, OpportunityQA
from funding.questionnaire import followup_questions, profile_answers
from funding.store import search_services, store_open

ELIGIBILITY_LABELS = {
    "eligible": "Apparently eligible",
    "preliminarily_eligible": "Preliminarily eligible",
    "uncertain": "Uncertain",
}


def main():
    logging.basicConfig(
        level=logging.INFO, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
    )
    st.set_page_config(page_title="Funding discovery", layout="wide")
    st.title("Funding discovery")
    st.caption(
        "Semantic recommendations and provisional eligibility assessments from extracted official sources."
    )
    config = Config.load(Path(os.getenv("FUNDING_CONFIG", str(DEFAULT_CONFIG))))
    if "questionnaire" not in st.session_state:
        with store_open(config) as store:
            st.session_state.questionnaire = store.questionnaire()
    questionnaire = st.session_state.questionnaire
    general = [q for q in questionnaire if q["is_general"]][
        : min(5, max(0, config.general_questions))
    ]
    specific = [q for q in questionnaire if not q["is_general"]]

    with st.form("profile"):
        description = st.text_area(
            "Describe your organization, current work, past projects and funding interests",
            height=140,
        )
        st.subheader("Organization and project questions")
        st.caption(
            "Answer in your own words. Leave unknown or inapplicable answers blank."
        )
        answers = {
            q["id"]: st.text_input(q["question"], key=f"general_{q['id']}")
            for q in general
        }
        submitted = st.form_submit_button("Find funding opportunities")
    if submitted:
        if not description.strip():
            st.warning("Enter a description to search for relevant opportunities.")
        else:
            profile = {
                "description": description,
                "answers": profile_answers(questionnaire, answers),
            }
            with (
                st.spinner("Retrieving opportunities and checking eligibility…"),
                search_services(config) as (store, embedder, decision),
            ):
                candidates = store.search(
                    embedder.embed([description])[0], config.top_k
                )
                results = evaluate(candidates, profile, decision, config)
            st.session_state.update(
                results=results,
                candidates=candidates,
                description=description,
                answers=answers,
                attempted=set(answers),
                round=0,
                qa_history={},
            )

    if "results" not in st.session_state:
        return
    results = st.session_state.results
    st.caption(
        "Results reflect the last submitted profile. Submit again to apply changes above."
    )
    st.subheader("Refine eligibility (optional)")
    questions = followup_questions(
        specific,
        results,
        st.session_state.attempted,
        min(3, max(0, config.followup_questions)),
    )
    if questions:
        with st.form(f"refine_{st.session_state.round}"):
            additional = {
                q["id"]: st.text_input(
                    q["question"], key=f"refine_{st.session_state.round}_{q['id']}"
                )
                for q in questions
            }
            if st.form_submit_button("Apply answers / skip blanks"):
                combined = {**st.session_state.answers, **additional}
                if any(value.strip() for value in additional.values()):
                    profile = {
                        "description": st.session_state.description,
                        "answers": profile_answers(questionnaire, combined),
                    }
                    with (
                        st.spinner("Reassessing opportunities…"),
                        DecisionClient.open(config.crawlstr.model) as decision,
                    ):
                        st.session_state.results = evaluate(
                            st.session_state.candidates, profile, decision, config
                        )
                st.session_state.answers = combined
                st.session_state.attempted.update(additional)
                st.session_state.round += 1
                st.rerun()
    else:
        st.caption(
            "No further preprocessed questions are linked to the remaining unresolved conditions."
        )
    ranked = [r for r in results if r["status"] != "ineligible"]
    st.caption(
        "Eligibility is inferred from available evidence, not an official determination. Calls may be closed; verify dates and full rules at the source."
    )
    if not ranked:
        st.info("No recommendations survived the current eligibility assessment.")
        return
    st.subheader("Ranked opportunities")
    st.caption(
        "Preliminarily eligible means no confirmed incompatibility was found, but some conditions still need checking. Uncertain means eligibility evidence is missing or none of the extracted conditions applies."
    )
    st.dataframe(
        [
            {
                "Record": r["id"],
                "Summary": r["summary"],
                "Eligibility": ELIGIBILITY_LABELS[r["status"]],
                "Score": round(r["score"], 3),
            }
            for r in ranked
        ],
        hide_index=True,
    )
    by_id = {r["id"]: r for r in ranked}
    selected = st.selectbox(
        "Inspect a recommendation",
        list(by_id),
        format_func=lambda i: f"{i}: {by_id[i]['summary'][:100]}",
    )
    record = by_id[selected]
    st.text(record["summary"])
    st.write("Official source:", record["detail_page_url"] or record["source_url"])
    pending = sum(check["status"] == "undetermined" for check in record["conditions"])
    if record["status"] == "preliminarily_eligible":
        st.info(
            f"Preliminarily eligible — {pending} condition(s) pending. Complete the follow-up questions or review the source before deciding."
        )
    with st.expander("Eligibility decisions and evidence", expanded=True):
        if not record["conditions"]:
            st.write("No extracted eligibility evidence is available.")
        for check in record["conditions"]:
            st.write(f"**{check['status'].replace('_', ' ').capitalize()}**")
            st.text(check["evidence"]["span"])
            evidence = check["evidence"]
            for item in [evidence, *evidence.get("covered", [])]:
                source = item["source"]
                label = source["kind"].capitalize()
                if source.get("heading") or source.get("title"):
                    label += f": {source.get('heading') or source.get('title')}"
                if source.get("page_start") is not None:
                    label += f", page {source['page_start']}"
                st.caption(label)
                if item is not evidence:
                    st.text(item["span"])
                if source.get("url"):
                    st.write(source["url"])

    st.subheader("Ask about this opportunity")
    history = st.session_state.qa_history.setdefault(selected, [])
    for previous_question, response in history:
        with st.chat_message("user"):
            st.text(previous_question)
        with st.chat_message("assistant"):
            render_answer(response)
    if question := st.chat_input(
        "Ask about eligibility, deadlines, funding, or requirements"
    ):
        with (
            st.spinner("Retrieving and verifying source evidence…"),
            search_services(config) as (store, embedder, decision),
            GenerationClient.open(config.crawlstr.generation) as generator,
        ):
            response = OpportunityQA(
                store, embedder, generator, decision, config, selected
            ).answer(question, history)
        history.append((question, response))
        st.rerun()


def render_answer(response: Answer):
    if not response.claims:
        st.text(ABSTENTION)
        return
    for i, claim in enumerate(response.claims, 1):
        st.write(f"{claim['claim']} [{i}]")
        with st.expander(f"[{i}] {claim['heading'] or 'Source excerpt'}"):
            st.text(claim["quote"])
            if claim["page_start"] is not None:
                st.caption(f"Page {claim['page_start']}")
            st.write(claim["url"])
    if not response.complete:
        st.caption(PARTIAL)


if __name__ == "__main__":
    main()
