// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["abc", "\u{E9}", "\u{1F600}", ""]
    let encodings: [UInt] = [NSUTF8StringEncoding, NSUTF16StringEncoding, NSUTF32StringEncoding, NSASCIIStringEncoding]
    r.record("lengthOfBytes", texts.map { t in encodings.map { ns(t).lengthOfBytes(using: $0) } })
}
