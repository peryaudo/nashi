// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h11_extra_argument(_ r: Recorder) {
    func units(_ s: NSString) -> [Int] { (0..<s.length).map { Int(s.character(at: $0)) } }
    let result = NSString.localizedStringWithFormat("abc", "x" as NSString)
    r.record("result", units(result))
}
