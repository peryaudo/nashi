// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_utf8(_ r: Recorder) {
    r.record("value", "caf\u{E9} \u{4E2D}".addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed))
}
