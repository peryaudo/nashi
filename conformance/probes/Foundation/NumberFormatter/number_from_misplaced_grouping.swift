// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_misplaced_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("short", f.number(from: "1,2")?.doubleValue)
    r.record("long", f.number(from: "1,2345")?.doubleValue)
    r.record("double", f.number(from: "1,,234")?.doubleValue)
    r.record("afterDecimal", f.number(from: "1.234,5")?.doubleValue)
}
