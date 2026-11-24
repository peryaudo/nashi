// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_without_width(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .currency
    f.paddingPosition = .afterPrefix
    f.paddingCharacter = "*"
    r.record("string", f.string(from: 5))
}
