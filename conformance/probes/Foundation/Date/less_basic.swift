// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_less_basic(_ r: Recorder) {
    let earlier = Date(timeIntervalSinceReferenceDate: 1)
    let later = Date(timeIntervalSinceReferenceDate: 2)
    r.record("earlierLessThanLater", earlier < later)
    r.record("laterLessThanEarlier", later < earlier)
}
