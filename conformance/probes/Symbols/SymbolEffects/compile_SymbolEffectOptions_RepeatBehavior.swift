// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_SymbolEffectOptions_RepeatBehavior(_ r: Recorder) {
    let _: SymbolEffectOptions.RepeatBehavior.Type = SymbolEffectOptions.RepeatBehavior.self
    let _: () -> SymbolEffectOptions.RepeatBehavior = { SymbolEffectOptions.RepeatBehavior.continuous }
    let _: () -> SymbolEffectOptions.RepeatBehavior = { SymbolEffectOptions.RepeatBehavior.periodic }
    let _: (Int?, Double?) -> SymbolEffectOptions.RepeatBehavior = { SymbolEffectOptions.RepeatBehavior.periodic($0, delay: $1) }
    let _: () -> SymbolEffectOptions.RepeatBehavior = { .periodic() }
    r.record("compiled", true)
}
