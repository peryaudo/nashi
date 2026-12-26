// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_other_types_default_against_choices(_ r: Recorder) {
    r.record("pulseLayer", PulseSymbolEffect.pulse == PulseSymbolEffect.pulse.byLayer)
    r.record("pulseWhole", PulseSymbolEffect.pulse == PulseSymbolEffect.pulse.wholeSymbol)
    r.record("scaleUp", ScaleSymbolEffect.scale == ScaleSymbolEffect.scale.up)
    r.record("scaleDown", ScaleSymbolEffect.scale == ScaleSymbolEffect.scale.down)
    r.record("appearUp", AppearSymbolEffect.appear == AppearSymbolEffect.appear.up)
    r.record("appearLayer", AppearSymbolEffect.appear == AppearSymbolEffect.appear.byLayer)
    r.record("disappearDown", DisappearSymbolEffect.disappear == DisappearSymbolEffect.disappear.down)
    r.record("disappearWhole", DisappearSymbolEffect.disappear == DisappearSymbolEffect.disappear.wholeSymbol)
    r.record("breathePlain", BreatheSymbolEffect.breathe == BreatheSymbolEffect.breathe.plain)
    r.record("breathePulse", BreatheSymbolEffect.breathe == BreatheSymbolEffect.breathe.pulse)
    r.record("rotateClockwise", RotateSymbolEffect.rotate == RotateSymbolEffect.rotate.clockwise)
    r.record("rotateCounter", RotateSymbolEffect.rotate == RotateSymbolEffect.rotate.counterClockwise)
    r.record("wiggleUp", WiggleSymbolEffect.wiggle == WiggleSymbolEffect.wiggle.up)
    r.record("wiggleLeft", WiggleSymbolEffect.wiggle == WiggleSymbolEffect.wiggle.left)
    r.record("drawOnIndividually", DrawOnSymbolEffect.drawOn == DrawOnSymbolEffect.drawOn.individually)
    r.record("drawOnLayer", DrawOnSymbolEffect.drawOn == DrawOnSymbolEffect.drawOn.byLayer)
    r.record("drawOffReversed", DrawOffSymbolEffect.drawOff == DrawOffSymbolEffect.drawOff.reversed)
    r.record("drawOffNonReversed", DrawOffSymbolEffect.drawOff == DrawOffSymbolEffect.drawOff.nonReversed)
    r.record("breatheChoices", BreatheSymbolEffect.breathe.plain == BreatheSymbolEffect.breathe.pulse)
    r.record("drawOffChoices", DrawOffSymbolEffect.drawOff.reversed == DrawOffSymbolEffect.drawOff.nonReversed)
    r.record("pulseSame", PulseSymbolEffect.pulse == PulseSymbolEffect.pulse)
    r.record("automaticSame", AutomaticSymbolEffect.automatic == AutomaticSymbolEffect.automatic)
}
