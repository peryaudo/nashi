// SPDX-License-Identifier: Apache-2.0
// Interaction: split gives slices that keep the parent's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_split_slices(_ r: Recorder) {
    let d = Data([1, 0, 2, 3, 0, 4])
    let parts = d.split(separator: 0)
    r.record("parts", parts.map { Array($0) })
    r.record("starts", parts.map { $0.startIndex })
}
