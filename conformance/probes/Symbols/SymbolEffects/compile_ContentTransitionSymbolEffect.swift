// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_ContentTransitionSymbolEffect(_ r: Recorder) {
    func require<T: ContentTransitionSymbolEffect>(_: T.Type) {}
    require(ReplaceSymbolEffect.self)
    let _: (any ContentTransitionSymbolEffect) -> Void = { _ in }
    r.record("compiled", true)
}
