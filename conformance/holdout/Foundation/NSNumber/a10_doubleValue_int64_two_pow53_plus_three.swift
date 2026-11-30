// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a10_doubleValue_int64_two_pow53_plus_three(_ r: Recorder) {
    r.record("doubleValue", String(NSNumber(value: Int64(9_007_199_254_740_995)).doubleValue))
}
