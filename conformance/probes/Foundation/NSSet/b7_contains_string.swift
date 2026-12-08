// SPDX-License-Identifier: Apache-2.0
// B7: an NSSet holding NSNumber(value: 1) cast as! Set<AnyHashable>: contains AnyHashable("1").
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b7_contains_string(_ r: Recorder) {
    let x = NSSet(array: [NSNumber(value: 1)]) as! Set<AnyHashable>
    r.record("contains", x.contains(AnyHashable("1")))
}
