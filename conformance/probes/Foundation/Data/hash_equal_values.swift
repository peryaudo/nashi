// SPDX-License-Identifier: Apache-2.0
// Equal buffers have equal hash values.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_equal_values(_ r: Recorder) {
    let a = Data([1, 2, 3])
    let b = Data([1, 2, 3])
    r.record("sameHash", a.hashValue == b.hashValue)
}
