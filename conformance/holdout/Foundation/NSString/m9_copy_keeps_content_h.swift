// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_copy_keeps_content_h(_ r: Recorder) {
    func units(_ x: NSString) -> [Int] { (0..<x.length).map { Int(x.character(at: $0)) } }
    let m = NSMutableString(string: "hello")
    let frozen = m.copy() as! NSString
    m.setString("bye")
    r.record("copy", units(frozen))
}
