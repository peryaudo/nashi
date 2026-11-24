// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_beforePrefix_negative(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 10
    f.paddingCharacter = "*"
    f.paddingPosition = .beforePrefix
    r.record("string", f.string(from: -42.5))
}
