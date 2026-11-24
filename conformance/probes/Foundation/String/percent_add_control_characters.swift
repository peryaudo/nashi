// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_control_characters(_ r: Recorder) {
    r.record("value", "a\u{0}b\n\u{7F}".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
