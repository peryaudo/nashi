// SPDX-License-Identifier: Apache-2.0
// B9: compare(_:) with another NSDate bridged with as Date.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_b9_compare_bridged(_ r: Recorder) {
    let a = NSDate(timeIntervalSinceReferenceDate: 1)
    let b = NSDate(timeIntervalSinceReferenceDate: 2)
    r.record("result", a.compare(b as Date).rawValue)
}
