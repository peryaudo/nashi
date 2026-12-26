// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_marble_thistle_canoe(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("first", Options.repeat(-3) == Options.repeat(0))
    r.record("second", Options.repeat(7) == Options.repeat(8))
    r.record("third", Options.repeat(500_000) == Options.repeat(2_000_000))
    r.record("fourth", Options.repeat(1) == Options.nonRepeating.speed(1))
}
