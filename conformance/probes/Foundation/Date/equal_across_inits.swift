// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_across_inits(_ r: Recorder) {
    let fromReference = Date(timeIntervalSinceReferenceDate: 0)
    let from1970 = Date(timeIntervalSince1970: Date.timeIntervalBetween1970AndReferenceDate)
    let relative = Date(timeInterval: 10, since: Date(timeIntervalSinceReferenceDate: -10))
    r.record("referenceEquals1970", fromReference == from1970)
    r.record("referenceEqualsRelative", fromReference == relative)
}
