// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_later_modifier_of_same_kind(_ r: Recorder) {
    let bounce = BounceSymbolEffect.bounce
    let scale = ScaleSymbolEffect.scale
    r.record("bounceUpUp", bounce.up.up == bounce.up)
    r.record("bounceUpDown", bounce.up.down == bounce.down)
    r.record("bounceDownUp", bounce.down.up == bounce.up)
    r.record("bounceLayerWhole", bounce.byLayer.wholeSymbol == bounce.wholeSymbol)
    r.record("bounceWholeLayer", bounce.wholeSymbol.byLayer == bounce.byLayer)
    r.record("scaleUpDown", scale.up.down == scale.down)
    r.record("scaleDownDown", scale.down.down == scale.down)
    r.record("scaleLayerWhole", scale.byLayer.wholeSymbol == scale.wholeSymbol)
    let drawOn = DrawOnSymbolEffect.drawOn
    let drawOff = DrawOffSymbolEffect.drawOff
    r.record("drawOnLayerThenIndividually", drawOn.byLayer.individually == drawOn.individually)
    r.record("drawOnLayerAndIndividuallyAgainstLayer", drawOn.byLayer.individually == drawOn.byLayer)
    r.record("drawOffLayerThenIndividually", drawOff.byLayer.individually == drawOff.individually)
    r.record("drawOffLayerAndIndividuallyAgainstLayer", drawOff.byLayer.individually == drawOff.byLayer)
    r.record("drawOffReversedOrders", drawOff.reversed.individually == drawOff.individually.reversed)
}
