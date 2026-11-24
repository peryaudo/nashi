// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_roundingMode_init_raw_value_unknown(_ r: Recorder) {
    r.record("seven", NumberFormatter.RoundingMode(rawValue: 7)?.rawValue)
    r.record("large", NumberFormatter.RoundingMode(rawValue: 500)?.rawValue)
}
