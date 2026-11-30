// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t2_objCType_magnitude_int_large(_ r: Recorder) {
    r.record("objCType0", String(cString: NSNumber(value: Int(1) << 40).objCType))
    r.record("objCType1", String(cString: NSNumber(value: Int(-1) << 40).objCType))
}
