// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_uint32(_ r: Recorder) {
    r.record("min", String(NSNumber(value: UInt32.min).uint32Value))
    r.record("max", String(NSNumber(value: UInt32.max).uint32Value))
}
