// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t2_objCType_magnitude_float_fraction(_ r: Recorder) {
    r.record("objCType0", String(cString: NSNumber(value: Float(1.5)).objCType))
}
