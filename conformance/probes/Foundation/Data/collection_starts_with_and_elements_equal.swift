// SPDX-License-Identifier: Apache-2.0
// Interaction: starts(with:) and elementsEqual with an array.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_starts_with_and_elements_equal(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("startsWith", d.starts(with: [1, 2] as [UInt8]))
    r.record("elementsEqual", d.elementsEqual([1, 2, 3] as [UInt8]))
}
