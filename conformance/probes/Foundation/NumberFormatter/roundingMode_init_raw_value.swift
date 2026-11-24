// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_init_raw_value(_ r: Recorder) {
    r.record("ceilingRoundTrip", NumberFormatter.RoundingMode(rawValue: NumberFormatter.RoundingMode.ceiling.rawValue) == .ceiling)
    r.record("halfUpRoundTrip", NumberFormatter.RoundingMode(rawValue: NumberFormatter.RoundingMode.halfUp.rawValue) == .halfUp)
}
