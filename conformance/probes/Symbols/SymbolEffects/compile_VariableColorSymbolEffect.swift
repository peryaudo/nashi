// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_VariableColorSymbolEffect(_ r: Recorder) {
    let _: VariableColorSymbolEffect.Type = VariableColorSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(VariableColorSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(VariableColorSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(VariableColorSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(VariableColorSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(VariableColorSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(VariableColorSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(VariableColorSymbolEffect.self)
    let _: (VariableColorSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.cumulative }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.dimInactiveLayers }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.hideInactiveLayers }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.iterative }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.nonReversing }
    let _: (VariableColorSymbolEffect) -> VariableColorSymbolEffect = { $0.reversing }
    r.record("compiled", true)
}
