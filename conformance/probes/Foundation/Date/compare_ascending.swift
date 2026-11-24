// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_ascending(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 1)
    let later = Date(timeIntervalSinceReferenceDate: 2)
    r.record("rawValue", earlier.compare(later).rawValue)
    r.record("isAscending", earlier.compare(later) == .orderedAscending)
}
