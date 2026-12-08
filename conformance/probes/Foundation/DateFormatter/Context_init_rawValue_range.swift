// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_Context_init_rawValue_range(_ r: Recorder) {
    var isNil: [Bool] = []
    var back: [Int] = []
    for raw in -1...6 {
        let context = Formatter.Context(rawValue: raw)
        isNil.append(context == nil)
        back.append(context?.rawValue ?? -100)
    }
    r.record("rawValues", Array(-1...6))
    r.record("isNil", isNil)
    r.record("rawValueBack", back)
}
