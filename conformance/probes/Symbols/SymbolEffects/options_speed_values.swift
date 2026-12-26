// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_options_speed_values(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("zeroMinusOne", Options.speed(0) == Options.speed(-1))
    r.record("zeroMinusTwo", Options.speed(0) == Options.speed(-2))
    r.record("zeroOne", Options.speed(0) == Options.speed(1))
    r.record("halfTwo", Options.speed(0.5) == Options.speed(2))
    r.record("twoTwo", Options.speed(2) == Options.speed(2))
    r.record("hundredThousand", Options.speed(100) == Options.speed(1000))
    r.record("billionHuge", Options.speed(1e9) == Options.speed(1e300))
    r.record("tinyZero", Options.speed(1e-300) == Options.speed(0))
    r.record("infinityHuge", Options.speed(.infinity) == Options.speed(1e300))
    r.record("nanItself", Options.speed(.nan) == Options.speed(.nan))
}
