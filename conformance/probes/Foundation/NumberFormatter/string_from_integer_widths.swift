// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_integer_widths(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("int8", f.string(from: NSNumber(value: Int8.min)))
    r.record("int64Max", f.string(from: NSNumber(value: Int64.max)))
    r.record("int64Min", f.string(from: NSNumber(value: Int64.min)))
    r.record("uint64Max", f.string(from: NSNumber(value: UInt64.max)))
}
