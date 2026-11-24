// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_1970_precision(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 0.1)
    r.record("isSum", date.timeIntervalSince1970 == 0.1 + 978307200.0)
    r.record("isDecimalLiteral", date.timeIntervalSince1970 == 978307200.1)
}
