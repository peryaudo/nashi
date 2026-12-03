// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a28_replacing_precomposed_in_decomposed_resume_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("units", u16(ns("re\u{301}sume\u{301}").replacingOccurrences(of: "\u{E9}", with: "E")))
}
