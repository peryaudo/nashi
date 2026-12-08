// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_cvararg_format_nonfinite_other(_ r: Recorder) {
    r.record("minusInfinity", String(format: "%f", -CGFloat.infinity))
    r.record("g", String(format: "%g", CGFloat.infinity))
}
