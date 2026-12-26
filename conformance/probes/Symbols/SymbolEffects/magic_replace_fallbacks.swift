// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_magic_replace_fallbacks(_ r: Recorder) {
    let base = ReplaceSymbolEffect.replace
    let first = base.magic(fallback: base.upUp)
    r.record("sameFallback", first == base.magic(fallback: base.upUp))
    r.record("otherFallback", first == base.magic(fallback: base.offUp))
    r.record("defaultAgainstDownUp", base.magic(fallback: base) == base.magic(fallback: base.downUp))
    r.record("fallbackLayer", base.magic(fallback: base.byLayer) == base.magic(fallback: base))
    r.record("receiverDirection", base.offUp.magic(fallback: base.upUp) == first)
    r.record("receiverLayer", base.wholeSymbol.magic(fallback: base.upUp) == first)
    r.record("hashAlike", first != base.magic(fallback: base.upUp) || first.hashValue == base.magic(fallback: base.upUp).hashValue)
    r.record("configurationFallbacks", first.configuration == base.magic(fallback: base.offUp).configuration)
    r.record("configurationReplace", first.configuration == base.configuration)
}
