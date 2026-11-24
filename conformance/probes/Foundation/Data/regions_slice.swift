// SPDX-License-Identifier: Apache-2.0
// Interaction: the regions of a slice hold only the slice's bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_regions_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let regions = d[1..<4].regions
    r.record("count", regions.count)
    r.record("bytes", regions.map { Array($0) })
}
