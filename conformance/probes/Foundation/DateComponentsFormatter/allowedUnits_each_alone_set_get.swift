// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_each_alone_set_get(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.allowedUnits = [.year]
    r.record("year", f.allowedUnits.rawValue)
    f.allowedUnits = [.month]
    r.record("month", f.allowedUnits.rawValue)
    f.allowedUnits = [.weekOfMonth]
    r.record("weekOfMonth", f.allowedUnits.rawValue)
    f.allowedUnits = [.day]
    r.record("day", f.allowedUnits.rawValue)
    f.allowedUnits = [.hour]
    r.record("hour", f.allowedUnits.rawValue)
    f.allowedUnits = [.minute]
    r.record("minute", f.allowedUnits.rawValue)
    f.allowedUnits = [.second]
    r.record("second", f.allowedUnits.rawValue)
}
