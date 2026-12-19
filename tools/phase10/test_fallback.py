"""Synthetic V2-F-10 comparisons only. No engine, device or timing tolerance."""
from fractions import Fraction
import unittest


def discrepancies(requested, negotiated, returned, start, end, visible_hz, backend,
                  visible_backend, *, extended_bound=False, extended_label=False):
    """Compare a one-second, unity-speed, uninterrupted fallback segment."""
    if negotiated != requested or negotiated not in (44100, 48000):
        return {"unsupported requested rate"}
    errors = set()
    frames = sum(returned)
    if frames != negotiated:
        errors.add("frame count")
    if end - start != Fraction(frames, negotiated):
        errors.add("position")
    if visible_hz != negotiated:
        errors.add("rate label")
    if backend != "Godot":
        errors.add("fallback not established")
    if visible_backend != backend:
        errors.add("backend label")
    if extended_label and not extended_bound:
        errors.add("unsupported chord label")
    return errors


class Fallback(unittest.TestCase):
    def segment(self, rate, **changes):
        blocks, tail = divmod(rate, 257)
        data = dict(requested=rate, negotiated=rate, returned=[257] * blocks + [tail],
                    start=3, end=4, visible_hz=rate, backend="Godot", visible_backend="Godot")
        return discrepancies(**{**data, **changes})

    def test_independent_clocks_and_labels(self):
        for rate in (44100, 48000):
            with self.subTest(rate=rate):
                self.assertEqual(self.segment(rate), set())
                self.assertEqual(self.segment(rate, end=3), {"position"})
                self.assertEqual(self.segment(rate, visible_backend="Oboe"), {"backend label"})
                self.assertEqual(self.segment(rate, backend="Oboe", visible_backend="Oboe"),
                                 {"fallback not established"})
                self.assertEqual(self.segment(rate, extended_label=True), {"unsupported chord label"})
                self.assertEqual(self.segment(rate, returned=[rate - 1], end=4 - Fraction(1, rate)),
                                 {"frame count"})
        self.assertEqual(self.segment(44100, end=3 + Fraction(44100, 48000)), {"position"})
        self.assertEqual(self.segment(44100, visible_hz=48000), {"rate label"})
        self.assertEqual(self.segment(44100, end=3 + Fraction(44100, 48000), visible_hz=48000),
                         {"position", "rate label"})

    def test_renegotiation(self):
        for old, new in ((44100, 48000), (48000, 44100)):
            with self.subTest(old=old, new=new):
                self.assertEqual(self.segment(old), set())
                self.assertEqual(self.segment(new, start=4, end=5), set())
                self.assertEqual(self.segment(new, start=4, end=4 + Fraction(new, old)), {"position"})
                self.assertEqual(self.segment(new, start=4, end=5, visible_hz=old), {"rate label"})
                self.assertEqual(self.segment(new, negotiated=old), {"unsupported requested rate"})
        self.assertEqual(self.segment(44100, negotiated=None), {"unsupported requested rate"})


if __name__ == "__main__":
    unittest.main(verbosity=2)
