// SPDX-License-Identifier: Apache-2.0
// range(of:) finds the bytes as a run.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_basic(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let x = d.range(of: Data([3, 4]))
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
