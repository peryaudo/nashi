// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_nslocale_language_direction_values(_ r: Recorder) {
    for v: UInt in 0...6 {
        r.record("raw:\(v)", NSLocale.LanguageDirection(rawValue: v).map { "\($0)" })
    }
    let cases: [NSLocale.LanguageDirection] = [.unknown, .leftToRight, .rightToLeft, .topToBottom, .bottomToTop]
    r.record("rawValues", cases.map { $0.rawValue })
    let alias: Locale.LanguageDirection = .leftToRight
    r.record("alias", alias == NSLocale.LanguageDirection.leftToRight)
}
