// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_AutomaticSymbolEffect(_ r: Recorder) {
    let _: AutomaticSymbolEffect.Type = AutomaticSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(AutomaticSymbolEffect.self)
    func require1<T: ContentTransitionSymbolEffect>(_: T.Type) {}
    require1(AutomaticSymbolEffect.self)
    func require2<T: TransitionSymbolEffect>(_: T.Type) {}
    require2(AutomaticSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(AutomaticSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(AutomaticSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(AutomaticSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(AutomaticSymbolEffect.self)
    let _: (AutomaticSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    r.record("compiled", true)
}
