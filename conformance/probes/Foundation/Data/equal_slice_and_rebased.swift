// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a slice equals a buffer with the same bytes and other indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_slice_and_rebased(_ r: Recorder) {
    let d = Data([9, 9, 1, 2, 3])
    r.record("equal", d[2...] == Data([1, 2, 3]))
}
