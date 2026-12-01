// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m5_replace_shorter(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "abcdef")
    m.replaceCharacters(in: NSRange(location: 1, length: 4), with: "X")
    r.record("units", units(m))
}
