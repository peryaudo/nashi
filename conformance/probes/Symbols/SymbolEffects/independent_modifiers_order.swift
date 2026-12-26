// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_independent_modifiers_order(_ r: Recorder) {
    let bounce = BounceSymbolEffect.bounce
    let scale = ScaleSymbolEffect.scale
    r.record("bounceBothOrders", bounce.up.byLayer == bounce.byLayer.up)
    r.record("bounceBothAgainstUp", bounce.up.byLayer == bounce.up)
    r.record("bounceBothAgainstLayer", bounce.up.byLayer == bounce.byLayer)
    r.record("scaleBothOrders", scale.down.wholeSymbol == scale.wholeSymbol.down)
    r.record("scaleBothAgainstDown", scale.down.wholeSymbol == scale.down)
    r.record("scaleBothAgainstWhole", scale.down.wholeSymbol == scale.wholeSymbol)
}
