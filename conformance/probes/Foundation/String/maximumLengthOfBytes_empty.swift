// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_empty(_ r: Recorder) {
    r.record("utf8", "".maximumLengthOfBytes(using: .utf8))
    r.record("utf16", "".maximumLengthOfBytes(using: .utf16))
}
