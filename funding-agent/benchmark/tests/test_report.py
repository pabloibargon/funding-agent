import unittest
from benchmark.report import claim_id, render

class ReportTest(unittest.TestCase):
    def test_ranking_counts_missed_target(self):
        cases = [{'task': 'matching', 'relevant': [2], 'ranking': [1, 2]},
                 {'task': 'matching', 'relevant': [3], 'ranking': [1, 2]}]
        report = render(cases)
        self.assertIn('Recall@3 50.0%', report)
        self.assertIn('MRR 0.250', report)

    def test_review_requires_complete_independent_judgments(self):
        case = {'task': 'qa', 'id': 'q', 'question': 'What?', 'claims': [{'claim': 'answer'}]}
        review = {'claim_id': claim_id(case, 0), 'faithful': True, 'relevant': False}
        report = render([case], [review])
        self.assertIn('Claim faithfulness: 100.0%', report)
        self.assertIn('claim answer relevance: 0.0%', report)
        for reviews in ([], [review, review], [{**review, 'faithful': None}]):
            with self.assertRaises(ValueError):
                render([case], reviews)

if __name__ == '__main__':
    unittest.main()
