// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_fraction(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.7)
    r.record("isSum", date.timeIntervalSince1970 == 0.7 + 978307200.0)
    r.record("isDecimalLiteral", date.timeIntervalSince1970 == 978307200.7)
    r.record("nan", Date(timeIntervalSince1970: .nan).timeIntervalSince1970)
}
