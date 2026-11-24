// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_empty(_ r: Recorder) {
    r.record("utf8", "".lengthOfBytes(using: .utf8))
    r.record("utf16", "".lengthOfBytes(using: .utf16))
}
