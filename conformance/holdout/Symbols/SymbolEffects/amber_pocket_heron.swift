// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_amber_pocket_heron(_ r: Recorder) {
    let base = ReplaceSymbolEffect.replace
    r.record("first", base.magic(fallback: base.downUp) == base.magic(fallback: base.offUp))
    r.record("second", base.offUp.downUp == base.downUp)
    r.record("third", base.downUp.wholeSymbol == base.wholeSymbol.downUp)
    r.record("fourth", base.byLayer.magic(fallback: base.offUp) == base.magic(fallback: base.offUp))
}
