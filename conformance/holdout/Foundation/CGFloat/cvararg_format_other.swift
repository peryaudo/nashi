// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_cvararg_format_other(_ r: Recorder) {
    r.record("e", String(format: "%.2e", CGFloat(12345.678)))
    r.record("f", String(format: "%.0f", CGFloat(2.5)))
}
