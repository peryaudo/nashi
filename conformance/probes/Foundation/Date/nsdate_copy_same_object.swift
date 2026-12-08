// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nsdate_copy_same_object(_ r: Recorder) {
    let date = NSDate()
    let copy = date.copy(with: nil) as AnyObject
    r.record("sameObject", copy === date)
    withExtendedLifetime(date) {}
}
