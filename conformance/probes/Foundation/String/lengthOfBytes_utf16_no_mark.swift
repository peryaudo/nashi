// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_utf16_no_mark(_ r: Recorder) {
    r.record("utf16", "ab".lengthOfBytes(using: .utf16))
    r.record("dataCount", "ab".data(using: .utf16)?.count)
}
