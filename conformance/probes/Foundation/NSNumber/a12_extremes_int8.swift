// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_int8(_ r: Recorder) {
    r.record("min", String(NSNumber(value: Int8.min).int8Value))
    r.record("max", String(NSNumber(value: Int8.max).int8Value))
}
