// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_ReplaceSymbolEffect(_ r: Recorder) {
    let _: ReplaceSymbolEffect.Type = ReplaceSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(ReplaceSymbolEffect.self)
    func require1<T: ContentTransitionSymbolEffect>(_: T.Type) {}
    require1(ReplaceSymbolEffect.self)
    func require2<T: Equatable>(_: T.Type) {}
    require2(ReplaceSymbolEffect.self)
    func require3<T: Hashable>(_: T.Type) {}
    require3(ReplaceSymbolEffect.self)
    func require4<T: Sendable>(_: T.Type) {}
    require4(ReplaceSymbolEffect.self)
    func require5<T: SendableMetatype>(_: T.Type) {}
    require5(ReplaceSymbolEffect.self)
    let _: (ReplaceSymbolEffect) -> ReplaceSymbolEffect = { $0.byLayer }
    let _: (ReplaceSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (ReplaceSymbolEffect) -> ReplaceSymbolEffect = { $0.downUp }
    let _: () -> ReplaceSymbolEffect = { ReplaceSymbolEffect.downUp }
    let _: (ReplaceSymbolEffect, ReplaceSymbolEffect) -> ReplaceSymbolEffect.MagicReplace = { $0.magic(fallback: $1) }
    let _: (ReplaceSymbolEffect) -> ReplaceSymbolEffect = { $0.offUp }
    let _: () -> ReplaceSymbolEffect = { ReplaceSymbolEffect.offUp }
    let _: (ReplaceSymbolEffect) -> ReplaceSymbolEffect = { $0.upUp }
    let _: () -> ReplaceSymbolEffect = { ReplaceSymbolEffect.upUp }
    let _: (ReplaceSymbolEffect) -> ReplaceSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
