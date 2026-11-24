// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_equal_fresh_formatters(_ r: Recorder) {
    let f = DateFormatter()
    let g = DateFormatter()
    r.record("equal", f == g)
}
