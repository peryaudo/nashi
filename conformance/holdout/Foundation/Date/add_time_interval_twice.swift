// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_add_time_interval_twice(_ r: Recorder) {
    var date = Date(timeIntervalSince1970: 0)
    date.addTimeInterval(0.1)
    date.addTimeInterval(0.2)
    r.record("since1970", date.timeIntervalSince1970)
    r.record("sameAsAddingTwice", date == Date(timeIntervalSince1970: 0).addingTimeInterval(0.1).addingTimeInterval(0.2))
    var endless = Date(timeIntervalSince1970: 0)
    endless.addTimeInterval(-.infinity)
    r.record("negativeInfinity", endless.timeIntervalSinceReferenceDate)
}
