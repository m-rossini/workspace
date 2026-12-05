import importlib.machinery
import importlib.util
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
loader = importlib.machinery.SourceFileLoader('checkpoint', str(ROOT / 'checkpoint'))
spec = importlib.util.spec_from_loader(loader.name, loader)
checkpoint = importlib.util.module_from_spec(spec)
loader.exec_module(checkpoint)


class CheckpointTest(unittest.TestCase):
    def test_scan_and_preserve_changes(self):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            codex = root / 'codex'
            session = codex / 'sessions' / '2026' / 'session.jsonl'
            session.parent.mkdir(parents=True)
            session.write_text(json.dumps({'type': 'session_meta', 'payload': {'id': 'one', 'cwd': '/repos/workspace', 'timestamp': '2026-01-01T00:00:00Z'}}) + '\n')
            claude = root / 'claude' / 'projects' / 'project'
            claude.mkdir(parents=True)
            bns = root / 'bns'
            (bns / '.git').mkdir(parents=True)
            (claude / 'two.jsonl').write_text(json.dumps({'cwd': str(bns), 'timestamp': '2026-01-02T00:00:00Z'}) + '\n')
            (claude / 'old.jsonl').write_text(json.dumps({'cwd': str(bns), 'timestamp': '2026-01-01T00:00:00Z'}) + '\n')
            data = root / 'data' / 'opencode'
            data.mkdir(parents=True)
            with sqlite3.connect(data / 'opencode.db') as db:
                db.execute('create table session(id, title, directory, time_created, time_updated, parent_id)')
                db.execute('insert into session values (?, ?, ?, ?, ?, ?)', ('three', 'photo', '/repos/photo', 1, 2, None))
            checkpoint.STATE = root / 'state'
            env = {'CODEX_HOME': str(codex), 'CLAUDE_CONFIG_DIR': str(root / 'claude'), 'XDG_DATA_HOME': str(root / 'data'), 'CODEX_THREAD_ID': 'one'}
            from unittest.mock import patch
            with patch.dict(os.environ, env), patch.object(sys, 'argv', ['checkpoint', 'take']):
                checkpoint.main()
            with patch.dict(os.environ, env), patch.object(sys, 'argv', ['checkpoint', 'rename', 'My session']):
                checkpoint.main()
            with patch.dict(os.environ, env), patch.object(sys, 'argv', ['checkpoint', 'close']):
                checkpoint.main()
            with patch.dict(os.environ, env), patch.object(sys, 'argv', ['checkpoint', 'take']):
                checkpoint.main()
            entries = {e['id']: e for e in json.loads((root / 'state' / 'sessions.json').read_text())}
            self.assertEqual(set(entries), {'one', 'two', 'three'})
            self.assertEqual((entries['one']['name'], entries['one']['state']), ('My session', 'closed'))
            self.assertIsNone(entries['one']['repo'])
            self.assertEqual(entries['two']['repo'], 'bns')
            self.assertEqual(entries['three']['state'], 'unknown')
            (root / 'state' / 'ignored.json').write_text(json.dumps([['claude', 'two']]))
            (root / 'state' / 'sessions.json').write_text(json.dumps([e for e in entries.values() if e['id'] != 'two']))
            with patch.dict(os.environ, env), patch.object(sys, 'argv', ['checkpoint', 'take']):
                checkpoint.main()
            self.assertNotIn('two', {e['id'] for e in json.loads((root / 'state' / 'sessions.json').read_text())})

    def test_hub_session_knows_the_repos_its_tool_calls_touched(self):
        with tempfile.TemporaryDirectory() as temp:
            hub = Path(temp) / 'workspace'
            for name in ('workspace', 'spot', 'spotdata', 'sysdyn'):
                (Path(temp) / name / '.git').mkdir(parents=True)
            from unittest.mock import patch
            with patch.object(checkpoint, 'ROOT', hub):
                calls = [f'ls {temp}/spotdata/src', 'cd ../sysdyn && make', f'cat {temp}/spotdata/a', f'ls {hub}/scripts', 'echo spot', 'import x from "../spot"']
                self.assertEqual(checkpoint.record('claude', 'x', cwd=str(hub), calls=calls)['works_on'], ['spotdata', 'sysdyn'])

    def test_no_id_cannot_change_another_session(self):
        env = {'PATH': os.environ['PATH'], 'HOME': '/nonexistent'}
        result = subprocess.run([str(ROOT / 'checkpoint'), 'close'], env=env, capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('Cannot identify the current session', result.stderr)


if __name__ == '__main__':
    unittest.main()
