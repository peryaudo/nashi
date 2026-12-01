// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c6_compare_forced_ordering_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    func cr(_ c: ComparisonResult) -> String {
        switch c {
        case .orderedAscending: return "ascending"
        case .orderedSame: return "same"
        case .orderedDescending: return "descending"
        @unknown default: return "unknown"
        }
    }
    let ciForced: NSString.CompareOptions = [.caseInsensitive, .forcedOrdering]
    let numForced: NSString.CompareOptions = [.numeric, .forcedOrdering]
    r.record("aaa_AAA", [cr(ns("Abc").compare("aBC", options: ciForced)), cr(ns("aBC").compare("Abc", options: ciForced))])
    r.record("a007_a7", [cr(ns("x01").compare("x1", options: numForced)), cr(ns("x1").compare("x01", options: numForced))])
    r.record("equal_alone", cr(ns("q9").compare("q9", options: .forcedOrdering)))
    r.record("aaa_AAA_without", cr(ns("Abc").compare("aBC", options: .caseInsensitive)))
}
