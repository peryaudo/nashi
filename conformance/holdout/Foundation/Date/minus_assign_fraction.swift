// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_minus_assign_fraction(_ r: Recorder) {
    var date = Date(timeIntervalSince1970: 0.9)
    date -= 0.2
    r.record("since1970", date.timeIntervalSince1970)
    r.record("sameAsMinus", date == Date(timeIntervalSince1970: 0.9) - 0.2)
    let copy = date
    date -= 5
    r.record("copy", copy.timeIntervalSince1970)
}
