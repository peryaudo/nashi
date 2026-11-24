// SPDX-License-Identifier: Apache-2.0
// Assigning through the generic subscript with a closed range.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_set_closed(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d[1...2] = Data([8, 9])
    r.record("bytes", Array(d))
}
