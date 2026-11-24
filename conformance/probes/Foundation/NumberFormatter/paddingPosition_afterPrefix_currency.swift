// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_afterPrefix_currency(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.formatWidth = 12
    f.paddingCharacter = "*"
    f.paddingPosition = .afterPrefix
    r.record("isSet", f.paddingPosition == .afterPrefix)
    r.record("string", f.string(from: 42.5))
}
