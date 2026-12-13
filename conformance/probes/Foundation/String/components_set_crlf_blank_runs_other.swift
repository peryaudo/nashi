// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_crlf_blank_runs_other(_ r: Recorder) {
    r.record("newlines", "a\r\n\r\n\r\nb".components(separatedBy: .newlines))
    r.record("whitespaces", "x \t y\r\n z".components(separatedBy: .whitespacesAndNewlines))
    r.record("leading", "\r\nq".components(separatedBy: .newlines))
}
