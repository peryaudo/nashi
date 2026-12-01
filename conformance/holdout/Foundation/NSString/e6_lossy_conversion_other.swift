// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e6_lossy_conversion_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let texts = ["\u{D6}", "\u{F1}", "\u{FB01}", "\u{4E2D}", "o\u{308}", "\u{1F44D}"]
    r.record("ascii_lossy", texts.map { dat(ns($0).data(using: NSASCIIStringEncoding, allowLossyConversion: true)) })
    let high: [UInt16] = [0xDC00]
    r.record("lone_surrogate_utf8_lossy", dat(NSString(characters: high, length: high.count).data(using: NSUTF8StringEncoding, allowLossyConversion: true)))
    let plain = ns("x-1")
    r.record("lossless_same", plain.data(using: NSASCIIStringEncoding, allowLossyConversion: true) == plain.data(using: NSASCIIStringEncoding, allowLossyConversion: false))
}
