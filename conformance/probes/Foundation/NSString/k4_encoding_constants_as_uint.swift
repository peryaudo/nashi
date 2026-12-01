// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k4_encoding_constants_as_uint(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func dat(_ d: Data?) -> [String: Any] { guard let d else { return ["nil": true] }; return ["nil": false, "bytes": d.map { Int($0) }] }
    let e: UInt = NSUTF8StringEncoding
    let a: UInt = NSASCIIStringEncoding
    r.record("data", dat(ns("hi").data(using: e)))
    r.record("lengthOfBytes", ns("hi").lengthOfBytes(using: a))
    r.record("canBeConverted", ns("hi").canBeConverted(to: a))
}
