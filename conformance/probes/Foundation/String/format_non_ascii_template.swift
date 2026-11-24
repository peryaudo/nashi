// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_format_non_ascii_template(_ r: Recorder) {
    r.record("value", String(format: "\u{E9}t\u{E9} %d \u{1F600} %@", 1, "\u{3042}"))
}
