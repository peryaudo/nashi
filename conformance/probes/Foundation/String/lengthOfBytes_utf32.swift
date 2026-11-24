// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_utf32(_ r: Recorder) {
    r.record("utf32", "a\u{1F600}".lengthOfBytes(using: .utf32))
}
