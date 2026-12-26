// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_WiggleSymbolEffect(_ r: Recorder) {
    let _: WiggleSymbolEffect.Type = WiggleSymbolEffect.self
    func require0<T: SymbolEffect>(_: T.Type) {}
    require0(WiggleSymbolEffect.self)
    func require1<T: DiscreteSymbolEffect>(_: T.Type) {}
    require1(WiggleSymbolEffect.self)
    func require2<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require2(WiggleSymbolEffect.self)
    func require3<T: Equatable>(_: T.Type) {}
    require3(WiggleSymbolEffect.self)
    func require4<T: Hashable>(_: T.Type) {}
    require4(WiggleSymbolEffect.self)
    func require5<T: Sendable>(_: T.Type) {}
    require5(WiggleSymbolEffect.self)
    func require6<T: SendableMetatype>(_: T.Type) {}
    require6(WiggleSymbolEffect.self)
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.backward }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.byLayer }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.clockwise }
    let _: (WiggleSymbolEffect) -> SymbolEffectConfiguration = { $0.configuration }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.counterClockwise }
    let _: (WiggleSymbolEffect, Double) -> WiggleSymbolEffect = { $0.custom(angle: $1) }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.down }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.forward }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.left }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.right }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.up }
    let _: (WiggleSymbolEffect) -> WiggleSymbolEffect = { $0.wholeSymbol }
    r.record("compiled", true)
}
