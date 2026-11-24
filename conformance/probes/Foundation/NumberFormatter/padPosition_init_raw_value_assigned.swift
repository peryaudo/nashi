// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_padPosition_init_raw_value_assigned(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 6
    f.paddingCharacter = "*"
    if let position = NumberFormatter.PadPosition(rawValue: NumberFormatter.PadPosition.afterSuffix.rawValue) {
        f.paddingPosition = position
    }
    r.record("string", f.string(from: 42))
}
