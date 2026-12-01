// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e8_lengthOfBytes_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["xy", "\u{20AC}", "\u{1F44D}\u{1F44D}", "a\u{0}"]
    let encodings: [UInt] = [NSUTF8StringEncoding, NSUTF16StringEncoding, NSUTF32StringEncoding, NSASCIIStringEncoding]
    r.record("lengthOfBytes", texts.map { t in encodings.map { ns(t).lengthOfBytes(using: $0) } })
}
