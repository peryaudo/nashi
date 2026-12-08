// SPDX-License-Identifier: Apache-2.0
// U26: debugDescription of a plain "ab".
import Foundation
import ProbeKit

func probe_Foundation_NSAttributedString_u26_debug_description_plain(_ r: Recorder) {
    r.record("text", NSAttributedString(string: "ab").debugDescription)
}
