// SPDX-License-Identifier: Apache-2.0
// K3: let a: NSArray = [1, "a"]: the count and whether it is an NSMutableArray at run time.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k3_literal_nsarray(_ r: Recorder) {
    let a: NSArray = [1, "a"]
    r.record("count", a.count)
    r.record("mutable", a.isKind(of: NSMutableArray.self))
}
