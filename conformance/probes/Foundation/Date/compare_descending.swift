// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compare_descending(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 1)
    let later = Date(timeIntervalSinceReferenceDate: 2)
    r.record("rawValue", later.compare(earlier).rawValue)
    r.record("isDescending", later.compare(earlier) == .orderedDescending)
}
