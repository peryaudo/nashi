// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingPosition_unnamed_raw_value(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 8
    f.paddingCharacter = "*"
    guard let p = NumberFormatter.PadPosition(rawValue: 99) else {
        r.record("constructed", false)
        return
    }
    f.paddingPosition = p
    r.record("constructed", true)
    r.record("raw", f.paddingPosition.rawValue)
    r.record("text", f.string(from: NSNumber(value: 12)))
}
