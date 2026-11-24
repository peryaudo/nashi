// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_sorted(_ r: Recorder) {
    let dates = [5.5, -3, 0, 978307200, -978307200, 0.25].map { Date(timeIntervalSinceReferenceDate: $0) }
    r.record("sorted", dates.sorted().map { $0.timeIntervalSinceReferenceDate })
}
