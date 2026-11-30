// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t2_objCType_magnitude_uint32_max(_ r: Recorder) {
    r.record("objCType0", String(cString: NSNumber(value: UInt32.max).objCType))
}
