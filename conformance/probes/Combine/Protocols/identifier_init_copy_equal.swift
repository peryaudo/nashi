// SPDX-License-Identifier: Apache-2.0
// A copy of an identifier equals the original.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_init_copy_equal(_ r: Recorder) {
    let a = CombineIdentifier()
    let b = a
    r.record("equal", a == b)
    r.record("sameHash", a.hashValue == b.hashValue)
}
