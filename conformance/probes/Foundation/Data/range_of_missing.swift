// SPDX-License-Identifier: Apache-2.0
// No match gives nil.
import Foundation
import ProbeKit

func probe_Foundation_Data_range_of_missing(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let x = d.range(of: Data([4, 3]))
    r.record("isNil", x == nil)
}
