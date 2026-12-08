// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether CGFloat encodes to the same JSON as its native Double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_encode_matches_double(_ r: Recorder) {
    let values: [Double] = [0.1, 1.0 / 3.0, 1e-7, 1e300, -2.5, 5e-324]
    r.record("equal", values.map { v -> Bool in
        let a = try? JSONEncoder().encode([CGFloat(v)])
        let b = try? JSONEncoder().encode([v])
        return a != nil && a == b
    })
}
