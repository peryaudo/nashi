// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_interval_since_precision(_ r: Recorder) {
    let a = Date(timeIntervalSinceReferenceDate: 0.1)
    let b = Date(timeIntervalSinceReferenceDate: 0.3)
    r.record("isDifference", b.timeIntervalSince(a) == 0.3 - 0.1)
    r.record("isDecimalLiteral", b.timeIntervalSince(a) == 0.2)
}
