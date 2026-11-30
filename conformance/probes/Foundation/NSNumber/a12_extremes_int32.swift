// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_int32(_ r: Recorder) {
    r.record("min", String(NSNumber(value: Int32.min).int32Value))
    r.record("max", String(NSNumber(value: Int32.max).int32Value))
}
