// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_crlf_blank_line(_ r: Recorder) {
    r.record("parts", "one\r\n\r\ntwo".components(separatedBy: .whitespacesAndNewlines))
}
