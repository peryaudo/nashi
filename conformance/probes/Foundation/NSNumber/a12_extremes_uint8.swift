// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_a12_extremes_uint8(_ r: Recorder) {
    r.record("min", String(NSNumber(value: UInt8.min).uint8Value))
    r.record("max", String(NSNumber(value: UInt8.max).uint8Value))
}
