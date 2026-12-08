// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nsdate_copy_through_nscopying(_ r: Recorder) {
    let date = NSDate()
    let copying: NSCopying = date
    let copy = copying.copy(with: nil)
    r.record("isNSDate", copy is NSDate)
    r.record("sameObject", (copy as AnyObject) === date)
    withExtendedLifetime(date) {}
}
