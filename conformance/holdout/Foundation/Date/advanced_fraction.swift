// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_advanced_fraction(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.7)
    r.record("sinceReference", date.advanced(by: 0.2).timeIntervalSinceReferenceDate)
    r.record("isSum", date.advanced(by: 0.2).timeIntervalSinceReferenceDate == 0.7 + 0.2)
    r.record("sameAsAdding", date.advanced(by: 0.2) == date.addingTimeInterval(0.2))
    r.record("negativeInfinity", date.advanced(by: -.infinity).timeIntervalSince1970)
}
