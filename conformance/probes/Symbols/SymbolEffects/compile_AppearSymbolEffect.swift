// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_AppearSymbolEffect(_ r: Recorder) {
    let _: AppearSymbolEffect.Type = AppearSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(AppearSymbolEffect.self)
    func require1<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require1(AppearSymbolEffect.self)
    func require2<T: TransitionSymbolEffect>(_: T.Type) {}
    require2(AppearSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(AppearSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(AppearSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(AppearSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(AppearSymbolEffect.self)
    let _: (AppearSymbolEffect) -> AppearSymbolEffect = { $0.byLayer }
    let _: (AppearSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (AppearSymbolEffect) -> AppearSymbolEffect = { $0.down }
    let _: (AppearSymbolEffect) -> AppearSymbolEffect = { $0.up }
    let _: (AppearSymbolEffect) -> AppearSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
