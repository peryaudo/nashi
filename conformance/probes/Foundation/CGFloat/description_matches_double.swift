// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether description is the native Double's for every value.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_description_matches_double(_ r: Recorder) {
    let values: [Double] = [0, -0.0, 1, 0.1, 1.0 / 3.0, 1e16, 1e-7, 5e-324, .infinity, .nan, 123456.789]
    r.record("equal", values.map { CGFloat($0).description == $0.description })
}
