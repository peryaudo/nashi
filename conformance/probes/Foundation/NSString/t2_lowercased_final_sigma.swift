// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t2_lowercased_final_sigma(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("utf16", u16(ns("\u{39F}\u{394}\u{39F}\u{3A3}").lowercased))
}
