// SPDX-License-Identifier: Apache-2.0
// String interpolation of an index set uses its description.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_string_interpolation(_ r: Recorder) {
    let s = IndexSet(integersIn: 3..<6)
    r.record("interpolated", "\(s)")
    r.record("sameAsDescription", "\(s)" == s.description)
}
