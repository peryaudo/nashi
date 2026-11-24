// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_positional(_ r: Recorder) {
    r.record("value", String(format: "%2$@ then %1$@", "first", "second"))
    r.record("repeated", String(format: "%1$d %1$d %2$d", 5, 6))
}
