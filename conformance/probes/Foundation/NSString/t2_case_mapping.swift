// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_t2_case_mapping(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func u16(_ s: String) -> [Int] { s.utf16.map { Int($0) } }
    r.record("ascii", [ns("Hello World").uppercased, ns("Hello World").lowercased])
    r.record("strasse", [u16(ns("Stra\u{DF}e").uppercased), u16(ns(ns("Stra\u{DF}e").uppercased).lowercased)])
    r.record("ligature_upper", u16(ns("\u{FB01}").uppercased))
    r.record("dotted_i_lower", u16(ns("\u{130}").lowercased))
    r.record("greek_lower", u16(ns("\u{39F}\u{394}\u{39F}\u{3A3}").lowercased))
    r.record("dz_upper", u16(ns("\u{1C6}").uppercased))
    r.record("unchanged", ns("12-34!?").uppercased)
    r.record("empty", [ns("").uppercased, ns("").lowercased])
    r.record("deseret_upper", u16(ns("\u{10428}").uppercased))
}
