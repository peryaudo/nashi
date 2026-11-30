// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v11_value_of_number_int32(_ r: Recorder) {
    let n = NSNumber(value: Int(5))
    r.record("objCType", String(cString: n.objCType))
    r.record("int32", n.value(of: Int32.self).map { Int($0) })
}
