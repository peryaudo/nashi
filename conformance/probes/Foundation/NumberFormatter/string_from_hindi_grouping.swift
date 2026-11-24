// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_hindi_grouping(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "hi_IN")
    f.numberStyle = .decimal
    r.record("string", f.string(from: 12345678.9))
}
