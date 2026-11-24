// SPDX-License-Identifier: Apache-2.0
// Interaction: a Set of Data keeps one of two equal buffers.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_set_removes_duplicates(_ r: Recorder) {
    let s: Set<Data> = [Data([1, 2]), Data([1, 2]), Data([2, 1]), Data()]
    r.record("count", s.count)
    r.record("containsEmpty", s.contains(Data()))
}
