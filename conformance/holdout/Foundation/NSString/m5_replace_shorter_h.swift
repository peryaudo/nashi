// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m5_replace_shorter_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "uvwxyz")
    m.replaceCharacters(in: NSRange(location: 0, length: 5), with: "A")
    r.record("units", units(m))
}
