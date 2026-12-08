// SPDX-License-Identifier: Apache-2.0
// Z3: whether hash of two NSNull() is equal.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z3_hash_equal(_ r: Recorder) {
    r.record("equal", NSNull().hash == NSNull().hash)
}
