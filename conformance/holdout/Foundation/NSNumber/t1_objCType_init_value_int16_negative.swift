// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t1_objCType_init_value_int16_negative(_ r: Recorder) {
    let n = NSNumber(value: Int16(-2))
    r.record("objCType", String(cString: n.objCType))
}
