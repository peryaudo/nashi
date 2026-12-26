// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_RotateSymbolEffect(_ r: Recorder) {
    let _: RotateSymbolEffect.Type = RotateSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(RotateSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(RotateSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(RotateSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(RotateSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(RotateSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(RotateSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(RotateSymbolEffect.self)
    let _: (RotateSymbolEffect) -> RotateSymbolEffect = { $0.byLayer }
    let _: (RotateSymbolEffect) -> RotateSymbolEffect = { $0.clockwise }
    let _: (RotateSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (RotateSymbolEffect) -> RotateSymbolEffect = { $0.counterClockwise }
    let _: (RotateSymbolEffect) -> RotateSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
