// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_copper_window_sparrow(_ r: Recorder) {
    r.record("first", WiggleSymbolEffect.wiggle.configuration == WiggleSymbolEffect.wiggle.left.configuration)
    r.record("second", AppearSymbolEffect.appear.up.configuration == DisappearSymbolEffect.disappear.up.configuration)
    r.record("third", RotateSymbolEffect.rotate.configuration == BreatheSymbolEffect.breathe.configuration)
    r.record("fourth", BreatheSymbolEffect.breathe.pulse.configuration == BreatheSymbolEffect.breathe.pulse.configuration)
}
