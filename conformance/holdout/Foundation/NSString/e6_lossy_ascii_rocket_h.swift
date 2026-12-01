// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e6_lossy_ascii_rocket_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    r.record("data", dat(ns("\u{1F680}").data(using: NSASCIIStringEncoding, allowLossyConversion: true)))
}
