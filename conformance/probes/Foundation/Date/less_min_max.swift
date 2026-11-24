// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_min_max(_ r: Recorder) {
    let dates = [5.5, -3, 0, 100, -100.5].map { Date(timeIntervalSinceReferenceDate: $0) }
    r.record("min", dates.min()?.timeIntervalSinceReferenceDate)
    r.record("max", dates.max()?.timeIntervalSinceReferenceDate)
    r.record("minOfTwo", min(dates[0], dates[1]).timeIntervalSinceReferenceDate)
}
