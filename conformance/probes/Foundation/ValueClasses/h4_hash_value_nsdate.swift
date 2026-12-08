// SPDX-License-Identifier: Apache-2.0
// H4: hashValue == hash for an NSDate.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_h4_hash_value_nsdate(_ r: Recorder) {
    let d = NSDate(timeIntervalSinceReferenceDate: 12.5)
    r.record("equal", d.hashValue == d.hash)
}
