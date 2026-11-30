// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t1_objCType_init_value_uint64(_ r: Recorder) {
    let n = NSNumber(value: UInt64(1))
    r.record("objCType", String(cString: n.objCType))
}
