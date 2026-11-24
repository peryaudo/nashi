// SPDX-License-Identifier: Apache-2.0
// The generic subscript with a closed range.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_closed(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[1...3]
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
