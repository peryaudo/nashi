// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_utf8_cjk(_ r: Recorder) {
    r.record("value", "\u{6F22}\u{5B57}x".lengthOfBytes(using: .utf8))
}
