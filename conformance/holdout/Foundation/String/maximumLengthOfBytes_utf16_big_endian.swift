// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_utf16_big_endian(_ r: Recorder) {
    r.record("value", "four".maximumLengthOfBytes(using: .utf16BigEndian))
}
