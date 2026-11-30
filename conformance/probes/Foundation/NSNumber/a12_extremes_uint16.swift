// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_uint16(_ r: Recorder) {
    r.record("min", String(NSNumber(value: UInt16.min).uint16Value))
    r.record("max", String(NSNumber(value: UInt16.max).uint16Value))
}
