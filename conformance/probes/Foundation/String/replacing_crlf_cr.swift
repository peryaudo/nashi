// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_crlf_cr(_ r: Recorder) {
    r.record("value", "a\r\nb".replacingOccurrences(of: "\r", with: "|"))
}
