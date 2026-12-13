// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_day_of_year_in_equality_and_json(_ r: Recorder) {
    let a = DateComponents(year: 2024)
    var b = a
    b.dayOfYear = 60
    r.record("equal", a == b)
    var withZero = a
    withZero.dayOfYear = 0
    r.record("zeroEqualsNil", a == withZero)
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("json", String(data: try! enc.encode(b), encoding: .utf8)!)
}
