// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_allowedUnits_all_set_get(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.allowedUnits = [.year, .month, .weekOfMonth, .day, .hour, .minute, .second]
    r.record("raw", f.allowedUnits.rawValue)
}
