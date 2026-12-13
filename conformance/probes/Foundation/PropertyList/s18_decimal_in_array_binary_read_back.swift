// SPDX-License-Identifier: Apache-2.0
// An NSDecimalNumber of "0.1" written as binary and read back: the double value and the integer value.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_in_array_binary_read_back(_ r: Recorder) {
    let n = NSDecimalNumber(string: "0.1")
    do {
        let d = try PropertyListSerialization.data(fromPropertyList: [n], format: .binary, options: 0)
        let v = try PropertyListSerialization.propertyList(from: d, options: [], format: nil)
        if let a = v as? [Any], let x = a.first as? NSNumber {
            r.record("double", x.doubleValue)
            r.record("int64", x.int64Value)
        } else { r.record("shape", false) }
    } catch {
        r.record("threw", true)
        r.record("code", (error as NSError).code)
    }
}
