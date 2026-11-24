// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_debug_description_custom(_ r: Recorder) {
    let tokens = Measurement(value: -1.5, unit: Unit(symbol: "token"))
    r.record("debugDescription", tokens.debugDescription)
    r.record("optional", String(describing: Optional(tokens)))
}
