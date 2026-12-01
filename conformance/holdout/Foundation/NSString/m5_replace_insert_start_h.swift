// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m5_replace_insert_start_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "xyz")
    m.replaceCharacters(in: NSRange(location: 0, length: 0), with: "QQ")
    r.record("units", units(m))
}
