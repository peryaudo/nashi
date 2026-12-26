// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_SymbolEffect(_ r: Recorder) {
    func requireHashable<T: Hashable>(_: T.Type) {}
    func requireSendable<T: Sendable>(_: T.Type) {}
    func check<E: SymbolEffect>(_ effect: E) {
        requireHashable(E.self)
        requireSendable(E.self)
        let _: SymbolEffectConfiguration = effect.configuration
    }
    let _: () -> AppearSymbolEffect = { .appear }
    let _: () -> AutomaticSymbolEffect = { .automatic }
    let _: () -> BounceSymbolEffect = { .bounce }
    let _: () -> BreatheSymbolEffect = { .breathe }
    let _: () -> DisappearSymbolEffect = { .disappear }
    let _: () -> DrawOffSymbolEffect = { .drawOff }
    let _: () -> DrawOnSymbolEffect = { .drawOn }
    let _: () -> PulseSymbolEffect = { .pulse }
    let _: () -> ReplaceSymbolEffect = { .replace }
    let _: () -> RotateSymbolEffect = { .rotate }
    let _: () -> ScaleSymbolEffect = { .scale }
    let _: () -> VariableColorSymbolEffect = { .variableColor }
    let _: () -> WiggleSymbolEffect = { .wiggle }
    r.record("compiled", true)
}
