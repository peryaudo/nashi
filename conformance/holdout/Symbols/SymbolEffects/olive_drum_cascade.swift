// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_olive_drum_cascade(_ r: Recorder) {
    let shake = WiggleSymbolEffect.wiggle
    r.record("first", shake.custom(angle: 270) == shake.up)
    r.record("second", shake.custom(angle: -180) == shake.custom(angle: 180))
    r.record("third", shake.custom(angle: 720) == shake.right)
    r.record("fourth", shake.down.custom(angle: 15) == shake.custom(angle: 15))
}
