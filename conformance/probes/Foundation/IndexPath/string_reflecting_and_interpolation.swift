// SPDX-License-Identifier: Apache-2.0
// String(reflecting:) and interpolation of paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_string_reflecting_and_interpolation(_ r: Recorder) {
    let ps: [IndexPath] = [[], [5], [1, 2]]
    r.record("reflecting", ps.map { String(reflecting: $0) })
    r.record("interpolated", ps.map { "\($0)" })
    r.record("describing", ps.map { String(describing: $0) })
}
