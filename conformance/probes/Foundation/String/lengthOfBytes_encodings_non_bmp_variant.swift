// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_encodings_non_bmp_variant(_ r: Recorder) {
    let text = "\u{1F600}\u{20AC}"
    r.record("utf8", text.lengthOfBytes(using: .utf8))
    r.record("utf16BE", text.lengthOfBytes(using: .utf16BigEndian))
    r.record("utf16", text.lengthOfBytes(using: .utf16))
    r.record("utf32LE", text.lengthOfBytes(using: .utf32LittleEndian))
    r.record("latin1", "x\u{3042}y".lengthOfBytes(using: .isoLatin1))
    r.record("ascii", "x\u{E9}".lengthOfBytes(using: .ascii))
    r.record("maxUtf16", text.maximumLengthOfBytes(using: .utf16))
    r.record("maxUtf16BE", "abcde".maximumLengthOfBytes(using: .utf16BigEndian))
    r.record("maxUtf8", "abcdefghijkl".maximumLengthOfBytes(using: .utf8))
}
