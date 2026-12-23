import json
import tempfile
import unittest
from pathlib import Path

from ai_usage import claude_sessions, price, table


class AiUsageTest(unittest.TestCase):
    def test_repeated_claude_message_is_counted_once(self):
        line = json.dumps({"message": {"id": "m1", "model": "claude-opus-5-6", "usage": {
            "input_tokens": 1, "cache_creation_input_tokens": 10,
            "cache_creation": {"ephemeral_1h_input_tokens": 10},
            "cache_read_input_tokens": 3, "output_tokens": 4}}})
        with tempfile.TemporaryDirectory() as home:
            project = Path(home, ".claude/projects/-work-my-repo")
            project.mkdir(parents=True)
            (project / "abcdefgh-1.jsonl").write_text(f"{line}\n{line}\n{{\"trunc")
            [(session, models)] = claude_sessions(Path("/work/my.repo"), Path(home))
        self.assertEqual(session, "abcdefgh")
        self.assertEqual(models["claude-opus-5-6"], {"input": 11, "cached": 3, "output": 4, "surcharge": 10})

    def test_long_haiku_request_has_its_own_price(self):
        def line(identifier, cached):
            return json.dumps({"message": {"id": identifier, "model": "claude-haiku-5-5", "usage": {
                "input_tokens": 1, "cache_read_input_tokens": cached, "output_tokens": 1}}})
        with tempfile.TemporaryDirectory() as home:
            project = Path(home, ".claude/projects/-work")
            project.mkdir(parents=True)
            (project / "abcdefgh-1.jsonl").write_text(line("m1", 5) + "\n" + line("m2", 100_000))
            [(_, models)] = claude_sessions(Path("/work"), Path(home))
        self.assertEqual(set(models), {"claude-haiku-5-5", "claude-haiku-5-5-long"})

    def test_price_includes_one_hour_cache_write_surcharge(self):
        million = {"input": 1_000_000, "cached": 1_000_000, "output": 1_000_000}
        self.assertAlmostEqual(price("claude-opus-5-6", million), 24.20)
        self.assertAlmostEqual(price("claude-opus-5-6", {**million, "surcharge": 1_000_000}), 28.20)

    def test_effort_levels_are_merged_and_unknown_price_is_not_guessed(self):
        tokens = {"input": 1000, "cached": 0, "output": 0}
        text = table("| header |", {"a": {"gemini-4-neon-high": tokens}, "b": {"gemini-4-neon-xhigh": tokens},
                                    "c": {"new-model": tokens}})
        self.assertIn("| Gemini Neon | 2,000 | 0 | 0 | 0.01 $ |", text)
        self.assertIn("| new-model | 1,000 | 0 | 0 | n/a |", text)


if __name__ == "__main__":
    unittest.main()
