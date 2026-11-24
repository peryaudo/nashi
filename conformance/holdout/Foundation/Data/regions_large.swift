// SPDX-License-Identifier: Apache-2.0
// The regions of a 5,000-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_regions_large(_ r: Recorder) {
    let d = Data(repeating: 3, count: 5000)
    let regions = d.regions
    r.record("count", regions.count)
    r.record("sizes", regions.map { $0.count })
}
