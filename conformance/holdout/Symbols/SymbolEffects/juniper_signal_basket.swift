// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_juniper_signal_basket(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("first", Options.speed(-5) == Options.speed(0))
    r.record("second", Options.speed(0.25) == Options.speed(0.5))
    r.record("third", Options.speed(5000) == Options.speed(1e12))
    r.record("fourth", Options.speed(4).speed(0.5) == Options.speed(0.5))
}
