// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_TransitionSymbolEffect(_ r: Recorder) {
    func require<T: TransitionSymbolEffect>(_: T.Type) {}
    require(AppearSymbolEffect.self)
    let _: (any TransitionSymbolEffect) -> Void = { _ in }
    r.record("compiled", true)
}
