// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_utf32(_ r: Recorder) {
    r.record("value", "abc".maximumLengthOfBytes(using: .utf32))
}
