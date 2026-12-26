// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_bounce_default_against_choices(_ r: Recorder) {
    let base = BounceSymbolEffect.bounce
    r.record("up", base == base.up)
    r.record("down", base == base.down)
    r.record("byLayer", base == base.byLayer)
    r.record("wholeSymbol", base == base.wholeSymbol)
    r.record("upAgainstDown", base.up == base.down)
    r.record("layerAgainstWhole", base.byLayer == base.wholeSymbol)
    r.record("upAgainstByLayer", base.up == base.byLayer)
    r.record("sameUp", base.up == BounceSymbolEffect.bounce.up)
}
