// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_DrawOnSymbolEffect(_ r: Recorder) {
    let _: DrawOnSymbolEffect.Type = DrawOnSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(DrawOnSymbolEffect.self)
    func require1<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require1(DrawOnSymbolEffect.self)
    func require2<T: TransitionSymbolEffect>(_: T.Type) {}
    require2(DrawOnSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(DrawOnSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(DrawOnSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(DrawOnSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(DrawOnSymbolEffect.self)
    let _: (DrawOnSymbolEffect) -> DrawOnSymbolEffect = { $0.byLayer }
    let _: (DrawOnSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (DrawOnSymbolEffect) -> DrawOnSymbolEffect = { $0.individually }
    let _: (DrawOnSymbolEffect) -> DrawOnSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
