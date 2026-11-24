// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_plus_assign_twice(_ r: Recorder) {
    var date = Date(timeIntervalSince1970: 0)
    date += 0.1
    date += 0.2
    r.record("since1970", date.timeIntervalSince1970)
    r.record("sameAsPlusTwice", date == (Date(timeIntervalSince1970: 0) + 0.1) + 0.2)
    var endless = Date(timeIntervalSince1970: 0)
    endless += -Double.infinity
    r.record("negativeInfinity", endless.timeIntervalSinceReferenceDate)
}
