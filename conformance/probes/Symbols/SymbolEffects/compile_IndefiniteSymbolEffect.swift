// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_compile_IndefiniteSymbolEffect(_ r: Recorder) {
    func require<T: IndefiniteSymbolEffect>(_: T.Type) {}
    require(ScaleSymbolEffect.self)
    let _: (any IndefiniteSymbolEffect) -> Void = { _ in }
    r.record("compiled", true)
}
