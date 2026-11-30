// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x3_anyhashable_dictionary_lookup(_ r: Recorder) {
    var byInt: [AnyHashable: String] = [:]
    byInt[AnyHashable(Int(7))] = "int"
    r.record("numberKey", byInt[AnyHashable(NSNumber(value: Int(7)))])
    var byNumber: [AnyHashable: String] = [:]
    byNumber[AnyHashable(NSNumber(value: Int(7)))] = "number"
    r.record("intKey", byNumber[AnyHashable(Int(7))])
}
