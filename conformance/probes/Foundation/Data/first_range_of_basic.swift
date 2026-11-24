// SPDX-License-Identifier: Apache-2.0
// Interaction: firstRange(of:) of DataProtocol agrees with range(of:).
import Foundation
import ProbeKit

func probe_Foundation_Data_first_range_of_basic(_ r: Recorder) {
    let d = Data([1, 2, 1, 2])
    let a = d.firstRange(of: Data([1, 2]))
    let b = d.range(of: Data([1, 2]))
    r.record("firstRange", a.map { [$0.lowerBound, $0.upperBound] })
    r.record("same", a == b)
}
