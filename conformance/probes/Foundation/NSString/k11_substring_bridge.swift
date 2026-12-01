// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k11_substring_bridge(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let text = "hello world"
    let sub = text.dropFirst(3).prefix(5)
    let x = sub as NSString
    r.record("units", units(x))
    r.record("length", x.length)
}
