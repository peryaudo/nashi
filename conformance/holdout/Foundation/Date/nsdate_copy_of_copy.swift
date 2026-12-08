// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nsdate_copy_of_copy(_ r: Recorder) {
    let date = NSDate()
    guard let first = date.copy(with: nil) as? NSDate else {
        r.record("isNSDate", false)
        return
    }
    let second = first.copy(with: nil) as AnyObject
    r.record("isNSDate", second is NSDate)
    r.record("sameObject", second === date)
    withExtendedLifetime((date, first)) {}
}
