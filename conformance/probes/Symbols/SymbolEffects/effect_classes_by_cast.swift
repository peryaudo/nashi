// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_effect_classes_by_cast(_ r: Recorder) {
    let effects: [(String, Any)] = [
        ("automatic", AutomaticSymbolEffect.automatic), ("bounce", BounceSymbolEffect.bounce), ("pulse", PulseSymbolEffect.pulse),
        ("variableColor", VariableColorSymbolEffect.variableColor), ("scale", ScaleSymbolEffect.scale), ("appear", AppearSymbolEffect.appear),
        ("disappear", DisappearSymbolEffect.disappear), ("replace", ReplaceSymbolEffect.replace),
        ("magic", ReplaceSymbolEffect.replace.magic(fallback: ReplaceSymbolEffect.replace)), ("breathe", BreatheSymbolEffect.breathe),
        ("rotate", RotateSymbolEffect.rotate), ("wiggle", WiggleSymbolEffect.wiggle), ("drawOn", DrawOnSymbolEffect.drawOn),
        ("drawOff", DrawOffSymbolEffect.drawOff), ("options", SymbolEffectOptions.default),
    ]
    for (name, value) in effects {
        r.record(name, [value is any SymbolEffect, value is any DiscreteSymbolEffect, value is any IndefiniteSymbolEffect,
                        value is any ContentTransitionSymbolEffect, value is any TransitionSymbolEffect])
    }
}
