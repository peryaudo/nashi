// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_whitespace_newline_blank_lines(_ r: Recorder) {
    r.record("parts", "k\r\n\r\n\r\nm n\n\nz".components(separatedBy: .whitespacesAndNewlines))
}
