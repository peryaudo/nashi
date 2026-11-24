// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_plus_fraction(_ r: Recorder) {
    let date = Date(timeIntervalSince1970: 0.7)
    r.record("since1970", (date + 0.2).timeIntervalSince1970)
    r.record("sameAsAdding", date + 0.2 == date.addingTimeInterval(0.2))
    r.record("negativeInfinity", (date + -Double.infinity).timeIntervalSinceReferenceDate)
}
