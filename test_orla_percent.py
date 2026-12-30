import unittest
from unittest.mock import patch

from orla_percent import _, Atspi, AXObject, AXUtilitiesApplication, OrlaPercent, messages
from orca.extension import SpeechOutput


class SpeechTest(unittest.TestCase):
    def setUp(self):
        self.extension = OrlaPercent.__new__(OrlaPercent)
        self.slider = object()
        self.path = "QApplication.OrlaPopup.OrlaPercent"
        self.app = "plasmashell"
        self.description = _("Percentage")
        self.enterContext(patch.object(AXObject, "get_role", return_value=Atspi.Role.SLIDER))
        self.enterContext(patch.object(AXObject, "get_accessible_id", lambda obj: self.path))
        self.enterContext(patch.object(AXObject, "get_description", lambda obj: self.description))
        self.enterContext(patch.object(AXUtilitiesApplication, "get_application", lambda obj: self.app))
        self.enterContext(patch.object(AXObject, "get_name", lambda app: app))

    def speak(self, text):
        return self.extension.on_speech_output(SpeechOutput(text, self.slider))

    def test_focus_and_adjustment(self):
        for low, high in [(0, 100), (45, 95)]:
            for value in range(low, high + 1):
                relative = int((value-low)/(high-low)*100)
                text = f"DP-2 deslizador horizontal {value} {messages.percentage(relative)}"
                expected = str(value) + _(" percent")
                self.assertEqual(self.speak(text).text, "DP-2 deslizador horizontal " + expected)
                self.assertTrue(self.speak(self.description).consume)
                self.assertEqual(self.speak(str(value)).text, expected)

    def test_mixer(self):
        self.path = "QApplication.OrlaPopup.VolumeRow_QML_295.OrlaPercent"
        for raw, expected in [("56.499", 56), ("56.5", 57), ("56,500244140625", 57),
                              ("136.700439453125", 137), ("150", 150)]:
            self.assertEqual(self.speak(raw).text, str(expected) + _(" percent"))
        self.description = _("Muted")
        self.assertEqual(self.speak("Rádio 57 " + messages.percentage(56)).text, "Rádio " + _("Muted"))
        self.assertEqual(self.speak("57").text, _("Muted") + ", 57" + _(" percent"))

    def test_position(self):
        self.path = "QApplication.OrlaPopup.OrlaPlayback"
        self.description = "0:23 de 1:30"
        self.assertEqual(self.speak("23 " + messages.percentage(25)).text, self.description)

    def test_passthrough(self):
        self.assertIsNone(self.speak("Aviso de reprodução"))
        self.assertIsNone(self.speak(self.description))
        self.app = "outro"
        self.assertIsNone(self.speak("57"))
        self.app = "plasmashell"
        self.path = "QApplication.Outro.OrlaPercent"
        self.assertIsNone(self.speak("57"))
        self.path = "QApplication.OrlaPopup.Slider"
        self.assertIsNone(self.speak("57"))
