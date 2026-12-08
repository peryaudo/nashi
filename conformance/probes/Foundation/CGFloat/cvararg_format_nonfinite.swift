// SPDX-License-Identifier: Apache-2.0
// Infinity and NaN through String(format:).
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_cvararg_format_nonfinite(_ r: Recorder) {
    r.record("infinity", String(format: "%f", CGFloat.infinity))
    r.record("nan", String(format: "%f", CGFloat.nan))
}
