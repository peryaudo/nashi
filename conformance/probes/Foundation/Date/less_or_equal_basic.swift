// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_or_equal_basic(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 1)
    let later = Date(timeIntervalSinceReferenceDate: 2)
    r.record("earlierLessOrEqualLater", earlier <= later)
    r.record("laterLessOrEqualEarlier", later <= earlier)
}
