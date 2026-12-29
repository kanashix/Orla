"""Use Orla's displayed value instead of Orca's relative slider percentage."""

import re
from decimal import Decimal, ROUND_HALF_UP

import gi

gi.require_version("Atspi", "2.0")
from gi.repository import Atspi
from orca import messages
from orca.ax_object import AXObject
from orca.ax_utilities_application import AXUtilitiesApplication
from orca.extension import Extension, SpeechOutputResult


_CONTROLS = (".OrlaPercent", ".OrlaPlayback")
_NUMBER = r"[0-9]+(?:[.,][0-9]+)?"
# Orca combines the raw AT-SPI value and a localized relative percentage on focus.
# During keyboard adjustment it can send the raw value alone.
_PERCENT = "|".join(
    re.escape(messages.percentage(n)).replace(str(n), r"[0-9]+")
    for n in (0, 1, 2)
)
_VALUE = re.compile(rf"(?<!\S)({_NUMBER})(?: (?:{_PERCENT}))?\s*$")


class OrlaPercent(Extension):
    GROUP_LABEL = "Orla"
    DESCRIPTION = "Lê os valores exibidos nos controles de volume, brilho, opacidade e reprodução."
    VERSION = "1.0"

    _last = None

    def on_speech_output(self, output):
        previous, self._last = self._last, None
        obj = output.obj
        if obj is None or AXObject.get_role(obj) != Atspi.Role.SLIDER:
            return None
        # The mixer inserts a dynamically named VolumeRow between popup and slider.
        path = AXObject.get_accessible_id(obj)
        if not path.startswith("QApplication.OrlaPopup.") or not path.endswith(_CONTROLS):
            return None
        if AXObject.get_name(AXUtilitiesApplication.get_application(obj)) != "plasmashell":
            return None

        # Let the timeline use its own elapsed/total text. Percent sliders use
        # the raw absolute value, even when their bounds are not 0 and 100.
        displayed = AXObject.get_description(obj)
        if not displayed:
            return None
        if previous == (obj, output.text) and output.text == displayed:
            return SpeechOutputResult.consume_output()
        match = _VALUE.search(output.text)
        if not match:
            return None
        if path.endswith(".OrlaPercent") and (displayed == "Em porcentagem" or
                                               (displayed == "Mudo" and match.start() == 0)):
            # Qt's Math.round rounds positive ties up, unlike Python's round.
            raw = Decimal(match[1].replace(",", "."))
            value = f"{raw.to_integral_value(rounding=ROUND_HALF_UP)} por cento"
            if displayed == "Mudo":
                value = "Mudo, " + value
        else:
            value = displayed
        self._last = (obj, displayed)
        return SpeechOutputResult.replace(output.text[:match.start()] + value)
