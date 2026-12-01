// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t4_components_decomposed_separator(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("pieces", ns("x\u{E9}y").components(separatedBy: "e\u{301}").map { u16($0) })
}
