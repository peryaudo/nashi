// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_DiscreteSymbolEffect(_ r: Recorder) {
    func require<T: DiscreteSymbolEffect>(_: T.Type) {}
    require(BounceSymbolEffect.self)
    let _: (any DiscreteSymbolEffect) -> Void = { _ in }
    r.record("compiled", true)
}
