// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_e6_lossy_same_when_lossless(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let s = ns("abc")
    r.record("lossless", dat(s.data(using: NSASCIIStringEncoding, allowLossyConversion: false)))
    r.record("lossy", dat(s.data(using: NSASCIIStringEncoding, allowLossyConversion: true)))
}
