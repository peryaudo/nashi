// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m11_after_changes_isEqual(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let m = NSMutableString(string: "hello")
    m.append(" world")
    m.deleteCharacters(in: NSRange(location: 0, length: 1))
    m.insert("H", at: 0)
    let s = ns("Hello world")
    r.record("isEqual", m.isEqual(to: s as String))
}
