// SPDX-License-Identifier: Apache-2.0
// B3: an NSSet of NSNumber(value: 1) cast as? Set<Int8>: is nil and the value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b3_int_as_int8(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: 1)])
    let x = s as? Set<Int8>
    r.record("is_nil", x == nil)
    r.record("value", x?.first.map { Int($0) })
}
