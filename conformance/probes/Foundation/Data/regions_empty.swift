// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the regions of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_regions_empty(_ r: Recorder) {
    let regions = Data().regions
    r.record("count", regions.count)
    r.record("sizes", regions.map { $0.count })
}
