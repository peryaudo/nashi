// SPDX-License-Identifier: Apache-2.0
// Interaction: lastRange(of:) of DataProtocol agrees with a backwards range(of:).
import Foundation
import ProbeKit

func probe_Foundation_Data_last_range_of_basic(_ r: Recorder) {
    let d = Data([1, 2, 1, 2])
    let a = d.lastRange(of: Data([1, 2]))
    let b = d.range(of: Data([1, 2]), options: .backwards)
    r.record("lastRange", a.map { [$0.lowerBound, $0.upperBound] })
    r.record("same", a == b)
}
