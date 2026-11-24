// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_groupingSeparator_set_nil(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.groupingSeparator = "_"
    f.groupingSeparator = nil
    r.record("readBack", f.groupingSeparator)
    r.record("string", f.string(from: 1234567.25))
}
