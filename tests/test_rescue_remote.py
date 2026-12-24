#!/usr/bin/env python3
"""rescue-remote keeps what the person said. Runs the real script on a made-up session, with a stub `claude`.

    python3 tests/test_rescue_remote.py
"""
import json
import os
import pathlib
import re
import subprocess
import tempfile
import unittest

SCRIPT = pathlib.Path(__file__).resolve().parent.parent / "bin/rescue-remote"


def extracted(*messages):
    with tempfile.TemporaryDirectory() as d:
        home = pathlib.Path(d).resolve()
        repo, stub = home / "repo", home / "bin"
        sessions = home / ".claude/projects" / re.sub("[^a-zA-Z0-9]", "-", str(repo))
        for p in (repo, stub, sessions):
            p.mkdir(parents=True)
        (stub / "claude").write_text("#!/bin/sh\nexit 0\n")
        (stub / "claude").chmod(0o755)
        (sessions / "s1.jsonl").write_text("".join(json.dumps(m) + "\n" for m in messages))
        subprocess.run(["bash", str(SCRIPT), str(repo)], check=True, capture_output=True,
                       env=dict(os.environ, HOME=str(home), PATH=f"{stub}:{os.environ['PATH']}"))
        return (repo / ".claude/previous-session.md").read_text()


class WhatThePersonSaid(unittest.TestCase):
    def test_a_message_as_claude_code_writes_it_today(self):
        """Its type is "user", not "human": every rescue had dropped them all."""
        got = extracted({"type": "user", "message": {"content": "Please fix the checkout page first"}},
                        {"type": "user", "message": {"content": [{"type": "text", "text": "Then look at the slow search"}]}},
                        {"type": "user", "message": {"content": [{"type": "tool_result", "content": "a long tool answer here"}]}})
        self.assertIn("### User\nPlease fix the checkout page first", got)
        self.assertIn("### User\nThen look at the slow search", got)
        self.assertNotIn("tool answer", got)

    def test_an_old_session_file(self):
        self.assertIn("### User\nPlease fix the checkout", extracted(
            {"type": "human", "message": {"content": "Please fix the checkout page first"}}))


if __name__ == "__main__":
    unittest.main()
