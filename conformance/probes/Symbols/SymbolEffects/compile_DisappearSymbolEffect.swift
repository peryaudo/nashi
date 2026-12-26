// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_DisappearSymbolEffect(_ r: Recorder) {
    let _: DisappearSymbolEffect.Type = DisappearSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(DisappearSymbolEffect.self)
    func require1<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require1(DisappearSymbolEffect.self)
    func require2<T: TransitionSymbolEffect>(_: T.Type) {}
    require2(DisappearSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(DisappearSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(DisappearSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(DisappearSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(DisappearSymbolEffect.self)
    let _: (DisappearSymbolEffect) -> DisappearSymbolEffect = { $0.byLayer }
    let _: (DisappearSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (DisappearSymbolEffect) -> DisappearSymbolEffect = { $0.down }
    let _: (DisappearSymbolEffect) -> DisappearSymbolEffect = { $0.up }
    let _: (DisappearSymbolEffect) -> DisappearSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
