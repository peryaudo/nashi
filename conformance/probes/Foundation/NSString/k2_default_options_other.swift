// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k2_default_options_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func big(_ v: Int) -> Any { v > -(1 << 53) && v < (1 << 53) ? v : String(v) }
    func rng(_ x: NSRange) -> [Any] { x.location == NSNotFound ? [true, "NSNotFound", big(x.length)] : [false, big(x.location), big(x.length)] }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let s = ns("cocoa!")
    let part = NSRange(location: 1, length: 3)
    r.record("compare", [cr(s.compare("ocoa", range: part)), cr(s.compare("ocoa", options: [], range: part))])
    r.record("range_of", [rng(s.range(of: "o", range: part)), rng(s.range(of: "o", options: [], range: part))])
    let set = CharacterSet(charactersIn: "c")
    r.record("rangeOfCharacter", [rng(s.rangeOfCharacter(from: set, range: part)), rng(s.rangeOfCharacter(from: set, options: [], range: part))])
    r.record("replacingOccurrences", [s.replacingOccurrences(of: "o", with: "e", range: part), s.replacingOccurrences(of: "o", with: "e", options: [], range: part)])
    let m1 = NSMutableString(string: "cocoa!")
    let m2 = NSMutableString(string: "cocoa!")
    let c1 = m1.replaceOccurrences(of: "o", with: "e", range: part)
    let c2 = m2.replaceOccurrences(of: "o", with: "e", options: [], range: part)
    r.record("replaceOccurrences", [c1, c2])
    r.record("replaceOccurrences_content", [m1 as String, m2 as String])
    r.record("compare_short", cr(s.compare("cocoa!")))
    r.record("range_short", rng(s.range(of: "coa")))
}
