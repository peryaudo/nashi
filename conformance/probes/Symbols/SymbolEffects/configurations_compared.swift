// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_configurations_compared(_ r: Recorder) {
    r.record("bounceSame", BounceSymbolEffect.bounce.configuration == BounceSymbolEffect.bounce.configuration)
    r.record("bounceUp", BounceSymbolEffect.bounce.configuration == BounceSymbolEffect.bounce.up.configuration)
    r.record("bounceUpDown", BounceSymbolEffect.bounce.up.configuration == BounceSymbolEffect.bounce.down.configuration)
    r.record("bouncePulse", BounceSymbolEffect.bounce.configuration == PulseSymbolEffect.pulse.configuration)
    r.record("scaleBounceUp", ScaleSymbolEffect.scale.up.configuration == BounceSymbolEffect.bounce.up.configuration)
    r.record("scaleLayer", ScaleSymbolEffect.scale.configuration == ScaleSymbolEffect.scale.byLayer.configuration)
    r.record("layerAcrossTypes", BounceSymbolEffect.bounce.byLayer.configuration == PulseSymbolEffect.pulse.byLayer.configuration)
    r.record("automaticReplace", AutomaticSymbolEffect.automatic.configuration == ReplaceSymbolEffect.replace.configuration)
    r.record("automaticBounce", AutomaticSymbolEffect.automatic.configuration == BounceSymbolEffect.bounce.configuration)
    r.record("colorStyles", VariableColorSymbolEffect.variableColor.iterative.configuration == VariableColorSymbolEffect.variableColor.cumulative.configuration)
}
