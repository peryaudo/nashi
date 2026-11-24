// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_paddingCharacter_non_bmp(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 5
    f.paddingCharacter = "\u{1F600}"
    r.record("readBack", f.paddingCharacter)
    r.record("utf16Count", f.string(from: 42)?.utf16.count)
    r.record("count", f.string(from: 42)?.count)
}
