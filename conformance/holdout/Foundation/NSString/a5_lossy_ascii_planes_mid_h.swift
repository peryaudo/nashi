// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a5_lossy_ascii_planes_mid_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    r.record("data", dat(ns("\u{1F601}\u{20001}\u{E0001}").data(using: NSASCIIStringEncoding, allowLossyConversion: true)))
}
