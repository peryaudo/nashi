// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a29_lowercased_alpha_sigma_alpha(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("units", u16(ns("\u{391}\u{3A3}\u{391}").lowercased))
}
