// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_equal_effects_hash_alike(_ r: Recorder) {
    func alike<T: Hashable>(_ a: T, _ b: T) -> [Bool] { return [a == b, a != b || a.hashValue == b.hashValue] }
    let bounce = BounceSymbolEffect.bounce
    let color = VariableColorSymbolEffect.variableColor
    r.record("bounceUpTwice", alike(bounce.up, bounce.up))
    r.record("bounceBothOrders", alike(bounce.up.byLayer, bounce.byLayer.up))
    r.record("colorStyle", alike(color.iterative.cumulative, color.cumulative))
    r.record("replaceDirection", alike(ReplaceSymbolEffect.replace.upUp, ReplaceSymbolEffect.upUp))
    r.record("options", alike(SymbolEffectOptions.speed(2).repeating, SymbolEffectOptions.repeating.speed(2)))
    r.record("configuration", alike(bounce.up.configuration, bounce.up.configuration))
    r.record("setCount", Set([bounce, bounce, bounce.up, bounce.up]).count)
}
