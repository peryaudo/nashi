// SPDX-License-Identifier: Apache-2.0
// Compile probe: a switch over the five named cases of NSLocale.LanguageDirection with `@unknown default`; the oracle rejects it without one in the Swift 6 language mode.
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_switch_NSLocale_LanguageDirection(_ r: Recorder) {
    func name(_ value: NSLocale.LanguageDirection) -> String {
        switch value {
        case .unknown: return "unknown"
        case .leftToRight: return "leftToRight"
        case .rightToLeft: return "rightToLeft"
        case .topToBottom: return "topToBottom"
        case .bottomToTop: return "bottomToTop"
        @unknown default: return "other"
        }
    }
    r.record("names", [name(.unknown), name(.leftToRight), name(.rightToLeft), name(.topToBottom), name(.bottomToTop)])
}
