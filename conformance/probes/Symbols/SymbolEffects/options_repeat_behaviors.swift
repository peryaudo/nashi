// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_options_repeat_behaviors(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("periodicRepeating", Options.repeat(.periodic) == Options.repeating)
    r.record("periodicContinuous", Options.repeat(.periodic) == Options.repeat(.continuous))
    r.record("periodicEmpty", Options.repeat(.periodic) == Options.repeat(.periodic(nil, delay: nil)))
    r.record("continuousRepeating", Options.repeat(.continuous) == Options.repeating)
    r.record("periodicCountThree", Options.repeat(.periodic(3)) == Options.repeat(3))
    r.record("periodicSameDelay", Options.repeat(.periodic(3, delay: 1)) == Options.repeat(.periodic(3, delay: 1)))
    r.record("periodicOtherDelay", Options.repeat(.periodic(3, delay: 1)) == Options.repeat(.periodic(3, delay: 2)))
    r.record("periodicNilZeroDelay", Options.repeat(.periodic(3)) == Options.repeat(.periodic(3, delay: 0)))
    r.record("periodicNegativeDelay", Options.repeat(.periodic(3, delay: -1)) == Options.repeat(.periodic(3, delay: 0)))
    r.record("periodicOtherCount", Options.repeat(.periodic(3)) == Options.repeat(.periodic(4)))
    r.record("periodicZeroOne", Options.repeat(.periodic(0)) == Options.repeat(.periodic(1)))
    r.record("instanceBehavior", Options.speed(2).repeat(.continuous) == Options.repeat(.continuous).speed(2))
    r.record("behaviorThenNot", Options.repeat(.continuous).nonRepeating == Options.nonRepeating)
    r.record("periodicCountEight", Options.repeat(.periodic(8)) == Options.repeat(8))
    r.record("delayOnlyRepeating", Options.repeat(.periodic(nil, delay: 2)) == Options.repeating)
    r.record("delayOnlyPeriodic", Options.repeat(.periodic(nil, delay: 1)) == Options.repeat(.periodic))
}
