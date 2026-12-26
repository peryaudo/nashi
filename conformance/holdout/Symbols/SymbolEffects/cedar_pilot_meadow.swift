// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_cedar_pilot_meadow(_ r: Recorder) {
    let shake = WiggleSymbolEffect.wiggle
    let spin = RotateSymbolEffect.rotate
    r.record("first", shake.left.byLayer == shake.byLayer.left)
    r.record("second", shake.left.byLayer == shake.left)
    r.record("third", spin.counterClockwise.wholeSymbol == spin.wholeSymbol.counterClockwise)
    r.record("fourth", spin.counterClockwise.wholeSymbol == spin.wholeSymbol)
}
