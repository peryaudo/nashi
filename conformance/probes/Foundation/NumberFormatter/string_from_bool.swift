// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_bool(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    r.record("true", f.string(from: NSNumber(value: true)))
    r.record("false", f.string(from: NSNumber(value: false)))
}
