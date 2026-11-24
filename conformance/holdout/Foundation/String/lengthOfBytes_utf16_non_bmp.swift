// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_utf16_non_bmp(_ r: Recorder) {
    r.record("utf16", "\u{1F680}".lengthOfBytes(using: .utf16BigEndian))
    r.record("utf32", "\u{1F680}".lengthOfBytes(using: .utf32LittleEndian))
}
