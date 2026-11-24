// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_reference_after_mutation(_ r: Recorder) {
    var date = Date(timeIntervalSinceReferenceDate: 10)
    date += 5
    r.record("afterPlusAssign", date.timeIntervalSinceReferenceDate)
    date.addTimeInterval(-20)
    r.record("afterAdd", date.timeIntervalSinceReferenceDate)
}
