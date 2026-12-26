// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_options_repeat_counts(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("zeroOne", Options.repeat(0) == Options.repeat(1))
    r.record("zeroMinusOne", Options.repeat(0) == Options.repeat(-1))
    r.record("oneMinusOne", Options.repeat(1) == Options.repeat(-1))
    r.record("zeroMinusSeven", Options.repeat(0) == Options.repeat(-7))
    r.record("nonRepeatingOne", Options.nonRepeating == Options.repeat(1))
    r.record("nonRepeatingZero", Options.nonRepeating == Options.repeat(0))
    r.record("twoThree", Options.repeat(2) == Options.repeat(3))
    r.record("twoTwo", Options.repeat(2) == Options.repeat(2))
    r.record("hundredThousand", Options.repeat(100) == Options.repeat(1000))
    r.record("millionMax", Options.repeat(1_000_000) == Options.repeat(Int.max))
    r.record("minZero", Options.repeat(Int.min) == Options.repeat(0))
    r.record("repeatingMax", Options.repeating == Options.repeat(Int.max))
}
