// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x6_literal_forms_equality(_ r: Recorder) {
    let five: NSNumber = 5
    let fiveDouble: NSNumber = 5.0
    let yes: NSNumber = true
    let one: NSNumber = 1
    r.record("literalVsInt", five == NSNumber(value: Int(5)))
    r.record("doubleVsInt", fiveDouble == five)
    r.record("trueVsOne", yes == one)
}
