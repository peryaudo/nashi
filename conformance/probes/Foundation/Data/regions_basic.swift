// SPDX-License-Identifier: Apache-2.0
// regions of a Data: how many there are and what they hold.
import Foundation
import ProbeKit

func probe_Foundation_Data_regions_basic(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let regions = d.regions
    r.record("count", regions.count)
    r.record("bytes", regions.map { Array($0) })
}
