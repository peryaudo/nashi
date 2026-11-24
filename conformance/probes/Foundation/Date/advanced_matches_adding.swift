// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_matches_adding(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("sameAsAdding", date.advanced(by: 0.1) == date.addingTimeInterval(0.1))
    r.record("sameAsPlus", date.advanced(by: 0.1) == date + 0.1)
}
