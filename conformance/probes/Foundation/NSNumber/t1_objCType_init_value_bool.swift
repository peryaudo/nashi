// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t1_objCType_init_value_bool(_ r: Recorder) {
    let n = NSNumber(value: true)
    r.record("objCType", String(cString: n.objCType))
}
