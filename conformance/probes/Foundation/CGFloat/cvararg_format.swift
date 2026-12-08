// SPDX-License-Identifier: Apache-2.0
// A CGFloat passed to String(format:) as a C double.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_cvararg_format(_ r: Recorder) {
    r.record("f", String(format: "%.3f", CGFloat(1.5)))
    r.record("g", String(format: "%g", CGFloat(0.1)))
    r.record("mixed", String(format: "%d:%.1f", 7, CGFloat(-2.25)))
}
