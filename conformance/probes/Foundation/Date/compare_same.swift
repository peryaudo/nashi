// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_same(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 5.5)
    r.record("rawValue", date.compare(Date(timeIntervalSinceReferenceDate: 5.5)).rawValue)
    r.record("isSame", date.compare(date) == .orderedSame)
}
