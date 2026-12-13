// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_h12_beyond_ascii(_ r: Recorder) {
    func units(_ s: NSString) -> [Int] { (0..<s.length).map { Int(s.character(at: $0)) } }
    let result = NSString.localizedStringWithFormat("é%@", "😀")
    r.record("result", units(result))
}
