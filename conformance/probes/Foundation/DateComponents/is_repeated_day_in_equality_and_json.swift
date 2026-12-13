// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_is_repeated_day_in_equality_and_json(_ r: Recorder) {
    var a = DateComponents(year: 2024)
    let b = a
    a.isRepeatedDay = false
    r.record("falseVsNil", a == b)
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    r.record("jsonFalse", String(data: try! enc.encode(a), encoding: .utf8)!)
    a.isRepeatedDay = true
    r.record("jsonTrue", String(data: try! enc.encode(a), encoding: .utf8)!)
    let n = NSDateComponents()
    r.record("nsDefault", n.isRepeatedDay)
    n.isRepeatedDay = true
    r.record("nsSet", n.isRepeatedDay)
}
