// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_crlf_crlf_in_crcrlf(_ r: Recorder) {
    r.record("value", "\r\r\nb".replacingOccurrences(of: "\r\n", with: "|"))
}
