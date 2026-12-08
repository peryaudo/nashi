// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_shift_jis(_ r: Recorder) {
    r.record("kanaAndAscii", "\u{3042}a".maximumLengthOfBytes(using: .shiftJIS))
    r.record("ascii", "abc".maximumLengthOfBytes(using: .shiftJIS))
    r.record("windowsLatin1", "\u{3042}a".maximumLengthOfBytes(using: .windowsCP1252))
}
