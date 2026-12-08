// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_maximumLengthOfBytes_every_encoding(_ r: Recorder) {
    let encodings: [(String, String.Encoding)] = [
        ("ascii", .ascii), ("nonLossyASCII", .nonLossyASCII), ("isoLatin1", .isoLatin1),
        ("macOSRoman", .macOSRoman), ("windowsCP1252", .windowsCP1252),
        ("utf8", .utf8), ("utf16", .utf16), ("utf16BigEndian", .utf16BigEndian),
        ("utf16LittleEndian", .utf16LittleEndian), ("utf32", .utf32),
        ("utf32BigEndian", .utf32BigEndian), ("utf32LittleEndian", .utf32LittleEndian),
        ("unicode", .unicode), ("shiftJIS", .shiftJIS), ("japaneseEUC", .japaneseEUC),
    ]
    for (k, e) in encodings {
        r.record(k, ["abcd".maximumLengthOfBytes(using: e), "".maximumLengthOfBytes(using: e), "x".maximumLengthOfBytes(using: e)])
    }
}
