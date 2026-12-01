// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e1_encoding_values(_ r: Recorder) {
    let constants: [UInt] = [NSASCIIStringEncoding, NSUTF8StringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding, NSUnicodeStringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    r.record("values", constants.map { Int($0) })
    r.record("utf16_is_unicode", NSUTF16StringEncoding == NSUnicodeStringEncoding)
    let swift: [UInt] = [String.Encoding.ascii.rawValue, String.Encoding.utf8.rawValue, String.Encoding.isoLatin1.rawValue, String.Encoding.macOSRoman.rawValue, String.Encoding.unicode.rawValue, String.Encoding.utf16.rawValue, String.Encoding.utf16BigEndian.rawValue, String.Encoding.utf16LittleEndian.rawValue, String.Encoding.utf32.rawValue, String.Encoding.utf32BigEndian.rawValue, String.Encoding.utf32LittleEndian.rawValue]
    r.record("equal_to_string_encoding", zip(constants, swift).map { $0 == $1 })
}
