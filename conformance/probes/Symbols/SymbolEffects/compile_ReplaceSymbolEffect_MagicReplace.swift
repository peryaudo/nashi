// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_ReplaceSymbolEffect_MagicReplace(_ r: Recorder) {
    let _: ReplaceSymbolEffect.MagicReplace.Type = ReplaceSymbolEffect.MagicReplace.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(ReplaceSymbolEffect.MagicReplace.self)
    func require1<T: ContentTransitionSymbolEffect>(_: T.Type) {}
    require1(ReplaceSymbolEffect.MagicReplace.self)
    func require2<T: Equatable>(_: T.Type) {}
    require2(ReplaceSymbolEffect.MagicReplace.self)
    func require3<T: Hashable>(_: T.Type) {}
    require3(ReplaceSymbolEffect.MagicReplace.self)
    func require4<T: Sendable>(_: T.Type) {}
    require4(ReplaceSymbolEffect.MagicReplace.self)
    func require5<T: SendableMetatype>(_: T.Type) {}
    require5(ReplaceSymbolEffect.MagicReplace.self)
    let _: (ReplaceSymbolEffect.MagicReplace) -> SymbolEffectConfiguration = { $0.configuration }
    r.record("compiled", true)
}
