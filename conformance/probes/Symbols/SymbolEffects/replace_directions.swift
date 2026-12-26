// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_replace_directions(_ r: Recorder) {
    let base = ReplaceSymbolEffect.replace
    r.record("downUp", base == base.downUp)
    r.record("offUp", base == base.offUp)
    r.record("upUp", base == base.upUp)
    r.record("layer", base == base.byLayer)
    r.record("whole", base == base.wholeSymbol)
    r.record("staticDownUp", ReplaceSymbolEffect.downUp == base.downUp)
    r.record("staticOffUp", ReplaceSymbolEffect.offUp == base.offUp)
    r.record("staticUpUp", ReplaceSymbolEffect.upUp == base.upUp)
    r.record("downUpOffUp", base.downUp == base.offUp)
    r.record("laterWins", base.upUp.offUp == base.offUp)
    r.record("layerThenDirection", base.byLayer.upUp == base.upUp.byLayer)
    r.record("layerAndDirectionAgainstDirection", base.upUp.byLayer == base.upUp)
    r.record("downUpThenUpUp", base.downUp.upUp == base.upUp)
    r.record("wholeAndDirectionOrders", base.offUp.wholeSymbol == base.wholeSymbol.offUp)
}
