// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m4_delete_half_of_pair_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "x\u{1F680}y")
    m.deleteCharacters(in: NSRange(location: 2, length: 1))
    r.record("units", units(m))
}
