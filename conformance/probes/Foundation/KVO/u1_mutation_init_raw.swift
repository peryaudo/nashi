// SPDX-License-Identifier: Apache-2.0
// U1: NSKeyValueSetMutationKind(rawValue:) over the values around its cases.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_mutation_init_raw(_ r: Recorder) {
    for n in 0...6 {
        let k = NSKeyValueSetMutationKind(rawValue: UInt(n))
        var name = "nil"
        if k == .union { name = "union" }
        if k == .minus { name = "minus" }
        if k == .intersect { name = "intersect" }
        if k == .set { name = "set" }
        if k != nil && name == "nil" { name = "unnamed" }
        r.record("raw_\(n)", name)
    }
}
