// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_wiggle_custom_angles(_ r: Recorder) {
    let base = WiggleSymbolEffect.wiggle
    r.record("zeroRight", base.custom(angle: 0) == base.right)
    r.record("ninetyDown", base.custom(angle: 90) == base.down)
    r.record("halfTurnLeft", base.custom(angle: 180) == base.left)
    r.record("minusNinetyUp", base.custom(angle: -90) == base.up)
    r.record("zeroFullTurn", base.custom(angle: 0) == base.custom(angle: 360))
    r.record("same", base.custom(angle: 45) == base.custom(angle: 45))
    r.record("otherAngle", base.custom(angle: 45) == base.custom(angle: 46))
    r.record("forwardRight", base.forward == base.right)
    r.record("backwardLeft", base.backward == base.left)
    r.record("clockwiseCounter", base.clockwise == base.counterClockwise)
    r.record("laterWins", base.up.custom(angle: 30) == base.custom(angle: 30))
    r.record("layerOrders", base.byLayer.custom(angle: 30) == base.custom(angle: 30).byLayer)
    r.record("thirtyFullTurn", base.custom(angle: 30) == base.custom(angle: 390))
    r.record("minusFortyFive", base.custom(angle: -45) == base.custom(angle: 315))
    r.record("pastTurnDown", base.custom(angle: 450) == base.down)
    r.record("pastTurnUp", base.custom(angle: 630) == base.up)
    r.record("leftThenCustom", base.left.custom(angle: 60) == base.custom(angle: 60))
    r.record("nanItself", base.custom(angle: .nan) == base.custom(angle: .nan))
}
