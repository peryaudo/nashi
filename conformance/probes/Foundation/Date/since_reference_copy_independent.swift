// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_since_reference_copy_independent(_ r: Recorder) {
    let original = Date(timeIntervalSinceReferenceDate: 50)
    var copy = original
    copy.addTimeInterval(25)
    r.record("original", original.timeIntervalSinceReferenceDate)
    r.record("copy", copy.timeIntervalSinceReferenceDate)
}
