// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e10_fastest_smallest_other(_ r: Recorder) {
    let known: [UInt] = [NSASCIIStringEncoding, NSUTF8StringEncoding, NSISOLatin1StringEncoding, NSMacOSRomanStringEncoding, NSUnicodeStringEncoding, NSUTF16StringEncoding, NSUTF16BigEndianStringEncoding, NSUTF16LittleEndianStringEncoding, NSUTF32StringEncoding, NSUTF32BigEndianStringEncoding, NSUTF32LittleEndianStringEncoding]
    let a: NSString = "xyz!"
    let b: NSString = "\u{FC}"
    let c: NSString = "\u{20AC}"
    let d: NSString = "\u{1F44D}"
    let e: NSString = ""
    let all = [a, b, c, d, e]
    r.record("fastest", all.map { Int($0.fastestEncoding) })
    r.record("smallest", all.map { Int($0.smallestEncoding) })
    r.record("fastest_known", all.map { known.contains($0.fastestEncoding) })
    r.record("smallest_known", all.map { known.contains($0.smallestEncoding) })
}
