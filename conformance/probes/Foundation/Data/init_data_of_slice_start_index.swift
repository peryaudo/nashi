// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether init(_:) with a slice keeps the slice's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_data_of_slice_start_index(_ r: Recorder) {
    let source = Data([1, 2, 3, 4, 5])
    let d = Data(source[2..<4])
    r.record("startIndex", d.startIndex)
    r.record("endIndex", d.endIndex)
}
