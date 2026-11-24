// SPDX-License-Identifier: Apache-2.0
// A needle found far inside a 1,000-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_large(_ r: Recorder) {
    var d = Data(count: 1000)
    d[700] = 1; d[701] = 2; d[702] = 3
    let x = d.range(of: Data([1, 2, 3]))
    r.record("range", x.map { [$0.lowerBound, $0.upperBound] })
}
