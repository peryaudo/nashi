// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_nilSymbol_string_for_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let before = f.string(for: nil)
    f.nilSymbol = "none"
    r.record("before", before)
    r.record("after", f.string(for: nil))
}
