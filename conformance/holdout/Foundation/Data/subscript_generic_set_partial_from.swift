// SPDX-License-Identifier: Apache-2.0
// Assigning through the generic subscript with a range that has no upper bound.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_set_partial_from(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d[3...] = Data([8, 9])
    r.record("bytes", Array(d))
}
