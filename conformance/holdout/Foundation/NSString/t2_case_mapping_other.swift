// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t2_case_mapping_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("ascii", [ns("aBc 9").uppercased, ns("aBc 9").lowercased])
    r.record("strasse", [u16(ns("Gro\u{DF}").uppercased), u16(ns(ns("Gro\u{DF}").uppercased).lowercased)])
    r.record("ligature_upper", u16(ns("\u{FB02}").uppercased))
    r.record("dotted_i_lower", u16(ns("x\u{130}").lowercased))
    r.record("greek_lower", u16(ns("\u{39A}\u{391}\u{39B}\u{39F}\u{3A3} \u{3A3}").lowercased))
    r.record("dz_upper", u16(ns("\u{1C9}").uppercased))
    r.record("unchanged", ns("#5 & 6.").uppercased)
    r.record("empty", [ns("").uppercased, ns("").lowercased])
    r.record("deseret_upper", u16(ns("\u{1044F}").uppercased))
}
