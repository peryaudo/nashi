// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_star_positional(_ r: Recorder) {
    r.record("value", String(format: "%3$*1$.*2$f", Int32(7), Int32(2), 3.5))
}
