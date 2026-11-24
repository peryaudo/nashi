// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_formatWidth_parse_padded(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.formatWidth = 8
    f.paddingCharacter = "*"
    r.record("padded", f.number(from: "******42")?.doubleValue)
    r.record("unpadded", f.number(from: "42")?.doubleValue)
}
