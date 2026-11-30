// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_v11_value_of_number_same_size(_ r: Recorder) {
    let n = NSNumber(value: Int(5))
    r.record("objCType", String(cString: n.objCType))
    r.record("int", n.value(of: Int.self).map { String($0) })
    r.record("double", n.value(of: Double.self).map { String($0.bitPattern, radix: 16) })
}
