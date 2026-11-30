// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t2_objCType_magnitude_uint64(_ r: Recorder) {
    r.record("objCType0", String(cString: NSNumber(value: UInt64(1)).objCType))
    r.record("objCType1", String(cString: NSNumber(value: UInt64.max).objCType))
}
