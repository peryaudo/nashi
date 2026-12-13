// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h11_empty_format(_ r: Recorder) {
    func units(_ s: NSString) -> [Int] { (0..<s.length).map { Int(s.character(at: $0)) } }
    let result = NSString.localizedStringWithFormat("")
    r.record("result", units(result))
}
