import pytest
from pydantic import ValidationError

from funding.qa import GeneratedAnswer, claim_supported, source_quote, source_url


def test_quote_preserves_actual_whitespace():
    text = "L’ajut és de fins a\n  30.000\u00a0euros per empresa."
    assert source_quote(text, "fins a 30.000 euros") == "fins a\n  30.000\u00a0euros"


@pytest.mark.parametrize(
    "quotation",
    ["", "  ", "fins a 50.000 euros", "L’ajut és de 30.000 euros", "fins a ... euros"],
)
def test_claim_requires_a_contiguous_literal_quote(quotation):
    assert (
        source_quote("L’ajut és de fins a 30.000 euros per empresa.", quotation) is None
    )


@pytest.mark.parametrize(
    "page,anchor,fragment",
    [
        (4, "Annex", "#page=4"),
        (None, "Àmbit / R+D", "#%C3%80mbit%20%2F%20R%2BD"),
        (None, None, "#original"),
    ],
)
def test_citation_points_to_the_page_or_encoded_section(page, anchor, fragment):
    base = "https://portal.example/ajuts?year=2027"
    assert (
        source_url(
            {
                "citation_id": "annex",
                "text": "Import màxim de 30.000 euros.",
                "heading": "Imports",
                "url": base + "#original",
                "page_start": page,
                "anchor": anchor,
            }
        )
        == base + fragment
    )


@pytest.mark.parametrize(
    "support,threshold,accepted",
    [(0.70, 0.70, True), (0.69, 0.70, False), (0.5, 0.4, False)],
)
def test_claim_support_requires_confidence_and_strict_preference(
    support, threshold, accepted
):
    assert (
        claim_supported({"supported": support, "unsupported": 1 - support}, threshold)
        is accepted
    )


def test_rejects_unexpected_generated_fields():
    with pytest.raises(ValidationError):
        GeneratedAnswer.model_validate(
            {
                "complete": True,
                "claims": [
                    {
                        "claim": "Només pimes.",
                        "quote": "Només pimes.",
                        "citation_id": "summary",
                        "extra": True,
                    }
                ],
            }
        )
