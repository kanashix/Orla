import gettext
import io
import json
import re
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LANGUAGES = {"pt": "Relógio", "es": "Reloj", "fr": "Horloge", "de": "Uhr"}


class Translations(unittest.TestCase):
    def test_catalogs(self):
        messages = set()
        for pattern in ("*.h", "*.qml", "br.*/contents/ui/*.qml"):
            for path in ROOT.glob(pattern):
                messages.update(re.findall(r'i18nd\("orla",\s*"([^"]+)"', path.read_text()))
        processes = (ROOT / "br.local.orla.monitor/contents/ui/processes.py").read_text()
        messages.update(re.findall(r'"message": "([^"]+)"', processes))
        events = (ROOT / "br.local.orla.dates/contents/ui/Dates.js").read_text()
        messages.update(re.findall(r'\[-?\d+,(?:\d+,)?"([^"]+)"', events))
        messages.difference_update({"Tiradentes", "Corpus Christi"})
        for lang, clock in LANGUAGES.items():
            with self.subTest(lang=lang):
                po = ROOT / "po" / f"{lang}.po"
                data = subprocess.check_output(
                    ["msgfmt", "--check-format", "-o", "-", po], timeout=10
                )
                catalog = gettext.GNUTranslations(io.BytesIO(data))
                self.assertEqual(catalog.gettext("Clock"), clock)
                keys = set(re.findall(r'^msgid "(.+)"', po.read_text(), re.M))
                self.assertFalse(messages - keys, messages - keys)
                for key in messages:
                    result = catalog.gettext(key)
                    self.assertTrue(result.strip(), key)
                    self.assertCountEqual(re.findall(r"%\d+", key), re.findall(r"%\d+", result), key)

    def test_widget_picker(self):
        packages = [ROOT / "metadata.json", *ROOT.glob("br.*/metadata.json")]
        self.assertEqual(len(packages), 5)
        for path in packages:
            plugin = json.loads(path.read_text())["KPlugin"]
            for field in ("Name", "Description"):
                for lang in (*LANGUAGES, "pt_BR"):
                    self.assertTrue(plugin[f"{field}[{lang}]"].strip(), path)
