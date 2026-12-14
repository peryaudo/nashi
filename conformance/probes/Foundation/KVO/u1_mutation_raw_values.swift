// SPDX-License-Identifier: Apache-2.0
// U1: the raw values of NSKeyValueSetMutationKind.
import Foundation
import ProbeKit

func probe_Foundation_KVO_u1_mutation_raw_values(_ r: Recorder) {
    r.record("union", Int(NSKeyValueSetMutationKind.union.rawValue))
    r.record("minus", Int(NSKeyValueSetMutationKind.minus.rawValue))
    r.record("intersect", Int(NSKeyValueSetMutationKind.intersect.rawValue))
    r.record("set", Int(NSKeyValueSetMutationKind.set.rawValue))
}
