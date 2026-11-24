// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_content_independent(_ r: Recorder) {
    r.record("asciiText", "abc".maximumLengthOfBytes(using: .utf8))
    r.record("cjkText", "\u{6F22}\u{5B57}\u{8A9E}".maximumLengthOfBytes(using: .utf8))
    r.record("nonBMP", "\u{1F600}".maximumLengthOfBytes(using: .utf8))
}
