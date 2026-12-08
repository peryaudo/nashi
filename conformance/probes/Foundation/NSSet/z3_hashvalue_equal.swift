// SPDX-License-Identifier: Apache-2.0
// Z3: whether hashValue of two NSNull() is equal.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_z3_hashvalue_equal(_ r: Recorder) {
    r.record("equal", NSNull().hashValue == NSNull().hashValue)
}
