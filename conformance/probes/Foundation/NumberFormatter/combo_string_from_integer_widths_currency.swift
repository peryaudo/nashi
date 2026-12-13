// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_combo_string_from_integer_widths_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .currency
    r.record("int8", f.string(from: NSNumber(value: Int8.min)))
    r.record("uint16", f.string(from: NSNumber(value: UInt16.max)))
    r.record("int64", f.string(from: NSNumber(value: Int64.max)))
    r.record("uint64", f.string(from: NSNumber(value: UInt64.max)))
}
