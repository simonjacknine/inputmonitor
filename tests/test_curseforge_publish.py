"""Offline regression tests for Input Monitor's release publisher."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
from types import SimpleNamespace
import unittest
import zipfile
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import package_release as pack
import publish_curseforge as pub


class PublisherTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.folder = Path(temp.name)
        self.version = next(line.split(':', 1)[1].strip() for line in
                            (pub.ROOT / 'InputMonitor/InputMonitor.toc').read_text().splitlines()
                            if line.startswith('## Version:'))
        self.tag = 'v' + self.version
        pack.build(pub.ROOT, self.tag, self.folder)
        self.filename = pub.archive_name(self.version)
        self.release = {'tagName': self.tag, 'isDraft': False, 'isPrerelease': False,
                        'body': '- Player notes', 'assets': [
                            {'name': self.filename}, {'name': 'SHA256SUMS.txt'}]}
        flavors = json.loads((pub.ROOT / 'tools/client-versions.json').read_text())['flavors']
        self.rows = [{'name': flavors[f]['version'], 'id': n} for n, f in enumerate(pub.FLAVORS, 1)]
        self.interfaces = [flavors[f]['interface'] for f in pub.FLAVORS]

    def fake_gh(self, *args):
        if args[1] == 'view':
            return SimpleNamespace(stdout=json.dumps(self.release))
        if args[1] == 'download':
            target = Path(args[args.index('--dir') + 1])
            for name in (self.filename, 'SHA256SUMS.txt'):
                shutil.copyfile(self.folder / name, target / name)
            return SimpleNamespace(stdout='')
        if args[0] == 'api' and '/commits/' in args[1]:
            return SimpleNamespace(stdout=json.dumps({'sha': '0' * 40}))
        self.fail(f'Unexpected gh call: {args}')

    def run_publisher(self, mode, enabled='true', reserved=True):
        calls = []
        def fake_cf(endpoint, token, *payload):
            calls.append((endpoint, payload))
            return self.rows if endpoint == '/game/versions' else {'id': 42}
        with patch.dict(os.environ, {'CURSEFORGE_ENABLED': enabled, 'CF_API_TOKEN': 'fake'}, clear=True), \
             patch.object(sys, 'argv', ['publisher', '--tag', self.tag, mode]), \
             patch.object(pub, 'gh', side_effect=self.fake_gh), \
             patch.object(pub, 'cf_json', side_effect=fake_cf), \
             patch.object(pub, 'reserve_upload', return_value=reserved) as reserve:
            pub.main()
            return calls, reserve.call_count

    def test_published_release_uploads_one_zip_for_all_five_flavors(self):
        calls, count = self.run_publisher('--publish')
        self.assertEqual(count, 1)
        self.assertEqual([x[0] for x in calls], ['/game/versions', '/projects/1849454/upload-file'])
        self.assertIn(b'"gameVersions": [1, 2, 3, 4, 5]', calls[1][1][0])
        self.assertIn(b'- Player notes', calls[1][1][0])

    def test_manual_dry_run_never_reserves_or_uploads(self):
        calls, count = self.run_publisher('--dry-run')
        self.assertEqual(count, 0)
        self.assertEqual([x[0] for x in calls], ['/game/versions'])

    def test_privacy_notice_is_versioned_and_does_not_change_older_changelogs(self):
        body = '- Player notes'
        for tag in ('v1.5.0', 'v1.5.0-hotfix'):
            self.assertEqual(pub.read_changelog({'tagName': tag, 'body': body}), body)
        for tag in ('v1.6.0', 'v1.6.0-hotfix', 'v1.10.0', 'v2.0.0'):
            notes = pub.read_changelog({'tagName': tag, 'body': body})
            self.assertTrue(notes.startswith(body))
            self.assertIn(f'/blob/{tag}/PRIVACY.md', notes)
            self.assertIn('/inputmonitor privacy', notes)
            self.assertEqual(pub.read_changelog({'tagName': tag, 'body': notes}), notes)

    def test_rejects_disabled_uploads_and_duplicate_reservations(self):
        with self.assertRaisesRegex(pub.PublishError, 'CURSEFORGE_ENABLED'):
            self.run_publisher('--publish', enabled='false')
        with self.assertRaisesRegex(pub.PublishError, 'already reserved'):
            self.run_publisher('--publish', reserved=False)

    def test_rejects_draft_prerelease_wrong_tag_and_empty_notes(self):
        for delta in ({'isDraft': True}, {'isPrerelease': True}, {'tagName': 'v0.0.0'}):
            with self.assertRaises(pub.PublishError):
                pub.release_version(self.tag, dict(self.release, **delta))
        with self.assertRaises(pub.PublishError):
            pub.read_changelog({'body': ' '})
        with self.assertRaises(pub.PublishError):
            pub.release_tag_parts(self.tag + '-rc1')

    def test_stable_and_hotfix_assets_require_checksum_and_every_interface(self):
        path = self.folder / self.filename
        checksums = pub.read_checksums(self.folder / 'SHA256SUMS.txt')
        pub.verify_asset(path, self.version, checksums, self.interfaces)
        with self.assertRaisesRegex(pub.PublishError, 'checksum'):
            pub.verify_asset(path, self.version, {}, self.interfaces)
        with self.assertRaisesRegex(pub.PublishError, 'interface'):
            pub.verify_asset(path, self.version, checksums, self.interfaces + [99999])
        hotfix = self.folder / 'hotfix'
        pack.build(pub.ROOT, self.tag + '-hotfix', hotfix)
        path = hotfix / pub.archive_name(self.version + '-hotfix')
        pub.verify_asset(path, self.version + '-hotfix', pub.read_checksums(hotfix / 'SHA256SUMS.txt'), self.interfaces)

    def test_version_resolution_fails_closed(self):
        pins = json.loads((pub.ROOT / 'tools/client-versions.json').read_text())['flavors']
        for rows in (self.rows[:-1], self.rows + [self.rows[0]]):
            with self.assertRaises(pub.PublishError):
                pub.resolve_versions(rows, pins, pub.FLAVORS)

    def test_build_rejects_missing_controller_graphic(self):
        source = self.folder / "src"
        shutil.copytree(pub.ROOT / "InputMonitor", source / "InputMonitor",
                        ignore=shutil.ignore_patterns("Xbox.tga"))
        shutil.copyfile(pub.ROOT / "LICENSE", source / "LICENSE")
        with self.assertRaisesRegex(ValueError, "Xbox.tga"):
            pack.build(source, self.tag, self.folder / "dist")

    def test_publisher_rejects_incomplete_art_even_with_matching_checksum(self):
        target = self.folder / "incomplete" / self.filename
        target.parent.mkdir()
        with zipfile.ZipFile(self.folder / self.filename) as src, zipfile.ZipFile(target, "w") as out:
            for name in src.namelist():
                if name != "InputMonitor/Art/Mouse/button.tga":
                    out.writestr(name, src.read(name))
        checksums = {self.filename: hashlib.sha256(target.read_bytes()).hexdigest()}
        with self.assertRaisesRegex(pub.PublishError, "button.tga"):
            pub.verify_asset(target, self.version, checksums, self.interfaces)
