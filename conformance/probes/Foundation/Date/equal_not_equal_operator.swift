// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_not_equal_operator(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 1)
    let b = Date(timeIntervalSinceReferenceDate: 2)
    r.record("differentAreNotEqual", a != b)
    r.record("sameAreNotEqual", a != a)
}
