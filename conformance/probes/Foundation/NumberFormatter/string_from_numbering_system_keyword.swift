// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_numbering_system_keyword(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US@numbers=arab")
    f.numberStyle = .decimal
    r.record("string", f.string(from: 1234.5))
}
