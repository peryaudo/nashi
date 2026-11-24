// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_integer_widths_unsigned(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("uint8", f.string(from: NSNumber(value: UInt8.max)))
    r.record("int32Min", f.string(from: NSNumber(value: Int32.min)))
    r.record("uint32Max", f.string(from: NSNumber(value: UInt32.max)))
}
