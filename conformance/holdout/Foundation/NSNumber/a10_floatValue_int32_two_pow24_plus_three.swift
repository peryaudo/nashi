// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a10_floatValue_int32_two_pow24_plus_three(_ r: Recorder) {
    r.record("floatValue", String(NSNumber(value: Int32(16_777_219)).floatValue))
}
