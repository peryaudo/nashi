// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_large_double(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("e20", f.string(from: 1e20))
    r.record("e45", f.string(from: 1e45))
    r.record("greatest", f.string(from: NSNumber(value: Double.greatestFiniteMagnitude))?.count)
}
