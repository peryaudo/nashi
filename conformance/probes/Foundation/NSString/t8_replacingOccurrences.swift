// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t8_replacingOccurrences(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("every", ns("a-b-c").replacingOccurrences(of: "-", with: "+"))
    r.record("none", ns("abc").replacingOccurrences(of: "x", with: "y"))
    r.record("replacement_contains_target", ns("aa").replacingOccurrences(of: "a", with: "aa"))
    r.record("overlap", ns("aaa").replacingOccurrences(of: "aa", with: "b"))
    r.record("empty_replacement", ns("a-b-c").replacingOccurrences(of: "-", with: ""))
}
