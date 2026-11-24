// SPDX-License-Identifier: Apache-2.0
// Boundary: a closed range of one index.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_empty_closed_edge(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("bytes", Array(d[2...2]))
}
