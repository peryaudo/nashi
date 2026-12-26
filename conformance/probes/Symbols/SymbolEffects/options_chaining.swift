// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_options_chaining(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("speedReplaced", Options.speed(2).speed(3) == Options.speed(3))
    r.record("speedMultiplied", Options.speed(2).speed(3) == Options.speed(6))
    r.record("speedBackToOne", Options.speed(2).speed(1) == Options.default)
    r.record("repeatingThenNot", Options.repeating.nonRepeating == Options.nonRepeating)
    r.record("notThenRepeating", Options.nonRepeating.repeating == Options.repeating)
    r.record("countThenCount", Options.repeat(2).repeat(5) == Options.repeat(5))
    r.record("countThenRepeating", Options.repeat(2).repeating == Options.repeating)
    r.record("countThenNil", Options.repeat(2).repeat(nil) == Options.repeat(nil))
    r.record("speedCountOrders", Options.speed(2).repeat(3) == Options.repeat(3).speed(2))
    r.record("speedKept", Options.speed(2).repeat(3) == Options.repeat(3))
    r.record("repeatingThenCount", Options.repeating.repeat(2) == Options.repeat(2))
}
