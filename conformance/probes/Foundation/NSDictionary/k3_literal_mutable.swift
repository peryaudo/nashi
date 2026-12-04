// SPDX-License-Identifier: Apache-2.0
// K3: whether let m: NSMutableDictionary = ["a": 1] builds, and whether m is an NSMutableDictionary at run time.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k3_literal_mutable(_ r: Recorder) {
    let m: NSMutableDictionary = ["a": 1]
    r.record("is_mutable", m.isKind(of: NSMutableDictionary.self))
    r.record("count", m.count)
}
