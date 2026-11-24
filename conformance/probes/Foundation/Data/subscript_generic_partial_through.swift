// SPDX-License-Identifier: Apache-2.0
// The generic subscript with a through-range includes its bound.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_partial_through(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    r.record("bytes", Array(d[...2]))
}
