// SPDX-License-Identifier: Apache-2.0
// B3: an NSSet of NSNumber(value: true) cast as? Set<Bool>: is nil and the value.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b3_bool_as_bool(_ r: Recorder) {
    let s = NSSet(array: [NSNumber(value: true)])
    let x = s as? Set<Bool>
    r.record("is_nil", x == nil)
    r.record("value", x?.first.map { $0 ? 1 : 0 })
}
