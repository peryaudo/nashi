// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e7_canBeConverted_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let high: [UInt16] = [0xDE00]
    let receivers: [NSString] = [ns("\u{FC}x"), ns("\u{20AC}"), NSString(characters: high, length: high.count), ns("abc")]
    let encodings: [UInt] = [NSASCIIStringEncoding, NSISOLatin1StringEncoding, NSUTF8StringEncoding, NSUTF16StringEncoding]
    r.record("canBeConverted", receivers.map { s in encodings.map { s.canBeConverted(to: $0) } })
    r.record("matches_data", receivers.map { s in encodings.map { s.canBeConverted(to: $0) == (s.data(using: $0) != nil) } })
}
