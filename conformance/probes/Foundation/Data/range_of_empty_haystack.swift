// SPDX-License-Identifier: Apache-2.0
// Boundary: a search in an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_empty_haystack(_ r: Recorder) {
    let x = Data().range(of: Data([1]))
    r.record("isNil", x == nil)
}
