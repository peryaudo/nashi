// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f10_rangeOfCharacter_case_insensitive_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    let s = ns("QUIZ")
    r.record("caseInsensitive", rng(s.rangeOfCharacter(from: CharacterSet(charactersIn: "z"), options: .caseInsensitive)))
    r.record("plain", rng(s.rangeOfCharacter(from: CharacterSet(charactersIn: "z"))))
}
