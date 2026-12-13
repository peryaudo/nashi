// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_positional_reordered_variant(_ r: Recorder) {
    r.record("objects", String(format: "%2$@ %3$@ %1$@ %2$@", "p", "q", "s"))
    r.record("mixed", String(format: "%2$d/%1$@", "id", 14))
}
