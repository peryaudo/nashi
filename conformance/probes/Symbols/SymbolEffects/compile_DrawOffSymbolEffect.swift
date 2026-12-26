// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_DrawOffSymbolEffect(_ r: Recorder) {
    let _: DrawOffSymbolEffect.Type = DrawOffSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(DrawOffSymbolEffect.self)
    func require1<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require1(DrawOffSymbolEffect.self)
    func require2<T: TransitionSymbolEffect>(_: T.Type) {}
    require2(DrawOffSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(DrawOffSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(DrawOffSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(DrawOffSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(DrawOffSymbolEffect.self)
    let _: (DrawOffSymbolEffect) -> DrawOffSymbolEffect = { $0.byLayer }
    let _: (DrawOffSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (DrawOffSymbolEffect) -> DrawOffSymbolEffect = { $0.individually }
    let _: (DrawOffSymbolEffect) -> DrawOffSymbolEffect = { $0.nonReversed }
    let _: (DrawOffSymbolEffect) -> DrawOffSymbolEffect = { $0.reversed }
    let _: (DrawOffSymbolEffect) -> DrawOffSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
