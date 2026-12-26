// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_SymbolEffectOptions(_ r: Recorder) {
    let _: SymbolEffectOptions.Type = SymbolEffectOptions.self
    func require0<T: Equatable>(_: T.Type) {}
    require0(SymbolEffectOptions.self)
    func require1<T: Hashable>(_: T.Type) {}
    require1(SymbolEffectOptions.self)
    func require2<T: Sendable>(_: T.Type) {}
    require2(SymbolEffectOptions.self)
    func require3<T: SendableMetatype>(_: T.Type) {}
    require3(SymbolEffectOptions.self)
    let _: () -> SymbolEffectOptions = { SymbolEffectOptions.default }
    let _: (SymbolEffectOptions) -> SymbolEffectOptions = { $0.nonRepeating }
    let _: () -> SymbolEffectOptions = { SymbolEffectOptions.nonRepeating }
    let _: (SymbolEffectOptions, Int?) -> SymbolEffectOptions = { $0.repeat($1) }
    let _: (SymbolEffectOptions, SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions = { $0.repeat($1) }
    let _: (Int?) -> SymbolEffectOptions = { SymbolEffectOptions.repeat($0) }
    let _: (SymbolEffectOptions.RepeatBehavior) -> SymbolEffectOptions = { SymbolEffectOptions.repeat($0) }
    let _: (SymbolEffectOptions) -> SymbolEffectOptions = { $0.repeating }
    let _: () -> SymbolEffectOptions = { SymbolEffectOptions.repeating }
    let _: (SymbolEffectOptions, Double) -> SymbolEffectOptions = { $0.speed($1) }
    let _: (Double) -> SymbolEffectOptions = { SymbolEffectOptions.speed($0) }
    r.record("compiled", true)
}
