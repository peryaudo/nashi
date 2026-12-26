// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_harbor_velvet_lantern(_ r: Recorder) {
    let spin = RotateSymbolEffect.rotate
    let gone = DisappearSymbolEffect.disappear
    r.record("first", spin.clockwise.counterClockwise == spin.counterClockwise)
    r.record("second", spin.wholeSymbol.byLayer == spin.byLayer)
    r.record("third", gone.down.up == gone.up)
    r.record("fourth", gone.byLayer.wholeSymbol == gone.wholeSymbol)
}
