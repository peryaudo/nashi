// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_options_static_and_instance(_ r: Recorder) {
    let base = SymbolEffectOptions.default
    r.record("nonRepeatingDefault", base == SymbolEffectOptions.nonRepeating)
    r.record("repeatingDefault", base == SymbolEffectOptions.repeating)
    r.record("speedOne", base == SymbolEffectOptions.speed(1))
    r.record("repeatNil", base == SymbolEffectOptions.repeat(nil))
    r.record("repeatingRepeatNil", SymbolEffectOptions.repeating == SymbolEffectOptions.repeat(nil))
    r.record("nonRepeatingAgainstRepeating", SymbolEffectOptions.nonRepeating == SymbolEffectOptions.repeating)
    r.record("repeatingInstance", base.repeating == SymbolEffectOptions.repeating)
    r.record("nonRepeatingInstance", base.nonRepeating == SymbolEffectOptions.nonRepeating)
    r.record("speedInstance", base.speed(2) == SymbolEffectOptions.speed(2))
    r.record("repeatInstance", base.repeat(4) == SymbolEffectOptions.repeat(4))
}
