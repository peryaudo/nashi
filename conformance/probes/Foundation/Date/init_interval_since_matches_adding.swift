// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_init_interval_since_matches_adding(_ r: Recorder) {
    let base = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("sameAsAdding", Date(timeInterval: 0.1, since: base) == base.addingTimeInterval(0.1))
    r.record("sameAsPlus", Date(timeInterval: 0.1, since: base) == base + 0.1)
    r.record("isSum", Date(timeInterval: 0.1, since: base).timeIntervalSinceReferenceDate == 0.3 + 0.1)
}
