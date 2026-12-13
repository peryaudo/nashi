// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h9_agrees_nsstring_argument(_ r: Recorder) {
    func units(_ s: NSString) -> [Int] { (0..<s.length).map { Int(s.character(at: $0)) } }
    let argument = NSString(string: "e\u{301}")
    let result = NSString.localizedStringWithFormat("%@", argument)
    let other = NSString(string: String(format: "%@", argument))
    r.record("result", units(result))
    r.record("formatted", units(other))
}
