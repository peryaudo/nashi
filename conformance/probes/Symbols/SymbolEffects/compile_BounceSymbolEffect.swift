// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_BounceSymbolEffect(_ r: Recorder) {
    let _: BounceSymbolEffect.Type = BounceSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(BounceSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(BounceSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(BounceSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(BounceSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(BounceSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(BounceSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(BounceSymbolEffect.self)
    let _: (BounceSymbolEffect) -> BounceSymbolEffect = { $0.byLayer }
    let _: (BounceSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (BounceSymbolEffect) -> BounceSymbolEffect = { $0.down }
    let _: (BounceSymbolEffect) -> BounceSymbolEffect = { $0.up }
    let _: (BounceSymbolEffect) -> BounceSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
