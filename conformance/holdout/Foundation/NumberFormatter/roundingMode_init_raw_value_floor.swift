// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_init_raw_value_floor(_ r: Recorder) {
    r.record("floorRoundTrip", NumberFormatter.RoundingMode(rawValue: NumberFormatter.RoundingMode.floor.rawValue) == .floor)
    r.record("nine", NumberFormatter.RoundingMode(rawValue: 9)?.rawValue)
}
