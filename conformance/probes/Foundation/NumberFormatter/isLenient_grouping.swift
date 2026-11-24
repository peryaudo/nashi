// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_isLenient_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.isLenient = true
    r.record("misplaced", f.number(from: "1,2,3")?.doubleValue)
    r.record("spaceGroup", f.number(from: "1 234")?.doubleValue)
    r.record("letters", f.number(from: "abc")?.doubleValue)
}
