// SPDX-License-Identifier: Apache-2.0
// B7: an NSSet holding NSNumber(value: 5) cast as! Set<AnyHashable>: contains AnyHashable(5.0).
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b7_contains_double_other(_ r: Recorder) {
    let x = NSSet(array: [NSNumber(value: 5)]) as! Set<AnyHashable>
    r.record("contains", x.contains(AnyHashable(5.0)))
}
