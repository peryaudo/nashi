// SPDX-License-Identifier: Apache-2.0
// The XML a property list gives an array holding an NSDecimalNumber of "0.1": the text between the array tags.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_in_array_xml(_ r: Recorder) {
    let n = NSDecimalNumber(string: "0.1")
    do {
        let d = try PropertyListSerialization.data(fromPropertyList: [n], format: .xml, options: 0)
        let s = String(decoding: d, as: UTF8.self)
        let a = s.range(of: "<array>")
        let b = s.range(of: "</array>")
        if let a, let b { r.record("body", String(s[a.upperBound..<b.lowerBound])) } else { r.record("body", nil as String?) }
    } catch {
        r.record("threw", true)
        r.record("code", (error as NSError).code)
    }
}
