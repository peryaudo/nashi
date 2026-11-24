// SPDX-License-Identifier: Apache-2.0
// The generic and the Range initializers agree.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_init_generic_equals_range_init(_ r: Recorder) {
    r.record("equal", IndexSet(integersIn: 2...5) == IndexSet(integersIn: 2..<6))
}
