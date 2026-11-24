// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_afterPrefix_custom_affixes(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.positivePrefix = "<"
    f.positiveSuffix = ">"
    f.formatWidth = 9
    f.paddingCharacter = "."
    f.paddingPosition = .afterPrefix
    r.record("string", f.string(from: 7.5))
}
