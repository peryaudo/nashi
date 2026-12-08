// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_nsdate_copy_is_nsdate(_ r: Recorder) {
    let date = NSDate()
    let copy = date.copy(with: nil)
    r.record("isNSDate", copy is NSDate)
}
