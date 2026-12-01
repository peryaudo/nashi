// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e10_smallestEncoding_chinese_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v = ns("\u{4E2D}\u{6587}").smallestEncoding
    let known: [UInt] = [NSASCIIStringEncoding, NSUTF8StringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding, NSUnicodeStringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    r.record("value", Int(v))
    r.record("is_one_of_eleven", known.contains(v))
}
