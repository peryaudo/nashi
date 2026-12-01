// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e9_maximumLengthOfBytes_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["hello", "\u{E9}"]
    let encodings: [UInt] = [NSASCIIStringEncoding, NSUTF8StringEncoding, NSUTF16StringEncoding, NSUTF32StringEncoding]
    r.record("maximumLengthOfBytes", texts.map { t in encodings.map { ns(t).maximumLengthOfBytes(using: $0) } })
    r.record("at_least_exact", texts.map { t in encodings.map { ns(t).maximumLengthOfBytes(using: $0) >= ns(t).lengthOfBytes(using: $0) } })
}
