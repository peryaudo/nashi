// SPDX-License-Identifier: Apache-2.0
// A Set of slices with equal bytes at different indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_slices_in_set(_ r: Recorder) {
    let d = Data([1, 2, 1, 2, 1, 2])
    let s: Set<Data> = [d[0..<2], d[2..<4], d[4..<6]]
    r.record("count", s.count)
}
