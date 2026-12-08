// SPDX-License-Identifier: Apache-2.0
// T11: NSDate(timeIntervalSinceNow: -1000) is earlier than NSDate() by compare(_:).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_t11_init_since_now_negative(_ r: Recorder) {
    let a = NSDate(timeIntervalSinceNow: -1000)
    r.record("result", a.compare(NSDate() as Date).rawValue)
}
