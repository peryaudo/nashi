// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t8_replacingOccurrences_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("every", ns("1..2..3").replacingOccurrences(of: "..", with: "/"))
    r.record("none", ns("xyz").replacingOccurrences(of: "a", with: "b"))
    r.record("replacement_contains_target", ns("xyx").replacingOccurrences(of: "x", with: "xx"))
    r.record("overlap", ns("zzzzz").replacingOccurrences(of: "zz", with: "y"))
    r.record("empty_replacement", ns("1..2").replacingOccurrences(of: ".", with: ""))
}
