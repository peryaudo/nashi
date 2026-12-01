// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c6_compare_forced_ordering(_ r: Recorder) {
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
    r.record("aaa_AAA", [cr(ns("aaa").compare("AAA", options: ciForced)), cr(ns("AAA").compare("aaa", options: ciForced))])
    r.record("a007_a7", [cr(ns("a007").compare("a7", options: numForced)), cr(ns("a7").compare("a007", options: numForced))])
    r.record("equal_alone", cr(ns("same").compare("same", options: .forcedOrdering)))
    r.record("aaa_AAA_without", cr(ns("aaa").compare("AAA", options: .caseInsensitive)))
}
