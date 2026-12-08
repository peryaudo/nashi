// SPDX-License-Identifier: Apache-2.0
// S9: the deprecated NSDate.date(with:) of 2001-03-24 10:45:32 +0600: the interval of the result cast to NSDate.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_s9_date_with(_ r: Recorder) {
    let x = NSDate.date(with: "2001-03-24 10:45:32 +0600")
    r.record("value", (x as? NSDate)?.timeIntervalSinceReferenceDate)
}
