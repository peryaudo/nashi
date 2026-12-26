// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_PulseSymbolEffect(_ r: Recorder) {
    let _: PulseSymbolEffect.Type = PulseSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(PulseSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(PulseSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(PulseSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(PulseSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(PulseSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(PulseSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(PulseSymbolEffect.self)
    let _: (PulseSymbolEffect) -> PulseSymbolEffect = { $0.byLayer }
    let _: (PulseSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (PulseSymbolEffect) -> PulseSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
