// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_ScaleSymbolEffect(_ r: Recorder) {
    let _: ScaleSymbolEffect.Type = ScaleSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(ScaleSymbolEffect.self)
    func require1<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require1(ScaleSymbolEffect.self)
    func require2<T: Equatable>(_: T.Type) {}
    require2(ScaleSymbolEffect.self)
    func require3<T: Hashable>(_: T.Type) {}
    require3(ScaleSymbolEffect.self)
    func require4<T: Sendable>(_: T.Type) {}
    require4(ScaleSymbolEffect.self)
    func require5<T: SendableMetatype>(_: T.Type) {}
    require5(ScaleSymbolEffect.self)
    let _: (ScaleSymbolEffect) -> ScaleSymbolEffect = { $0.byLayer }
    let _: (ScaleSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (ScaleSymbolEffect) -> ScaleSymbolEffect = { $0.down }
    let _: (ScaleSymbolEffect) -> ScaleSymbolEffect = { $0.up }
    let _: (ScaleSymbolEffect) -> ScaleSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
