// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_BreatheSymbolEffect(_ r: Recorder) {
    let _: BreatheSymbolEffect.Type = BreatheSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(BreatheSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(BreatheSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(BreatheSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(BreatheSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(BreatheSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(BreatheSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(BreatheSymbolEffect.self)
    let _: (BreatheSymbolEffect) -> BreatheSymbolEffect = { $0.byLayer }
    let _: (BreatheSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (BreatheSymbolEffect) -> BreatheSymbolEffect = { $0.plain }
    let _: (BreatheSymbolEffect) -> BreatheSymbolEffect = { $0.pulse }
    let _: (BreatheSymbolEffect) -> BreatheSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
