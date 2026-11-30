// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_t1_objCType_init_value_bool_false(_ r: Recorder) {
    let n = NSNumber(value: false)
    r.record("objCType", String(cString: n.objCType))
}
