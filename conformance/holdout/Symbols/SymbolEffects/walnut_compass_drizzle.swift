// SPDX-License-Identifier: Apache-2.0
import Symbols
import ProbeKit

@MainActor
func probe_Symbols_SymbolEffects_walnut_compass_drizzle(_ r: Recorder) {
    typealias Options = SymbolEffectOptions
    r.record("first", Options.repeat(.periodic(2, delay: 0.5)) == Options.repeat(.periodic(2, delay: 0.25)))
    r.record("second", Options.repeat(.periodic(5)) == Options.repeat(5))
    r.record("third", Options.repeat(.periodic(nil, delay: 3)) == Options.repeating)
    r.record("fourth", Options.repeating.repeat(6) == Options.repeat(6))
}
