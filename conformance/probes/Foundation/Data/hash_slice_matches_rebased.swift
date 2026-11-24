// SPDX-License-Identifier: Apache-2.0
// A slice hashes like an equal buffer with other indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_slice_matches_rebased(_ r: Recorder) {
    let d = Data([9, 1, 2, 3])
    r.record("sameHash", d[1...].hashValue == Data([1, 2, 3]).hashValue)
}
