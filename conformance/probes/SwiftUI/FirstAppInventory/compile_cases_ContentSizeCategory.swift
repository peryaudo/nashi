// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_cases_ContentSizeCategory(_ r: Recorder) {
    let reference = { (value: ContentSizeCategory) in
        switch value {
        case .extraSmall: break
        case .small: break
        case .medium: break
        case .large: break
        case .extraLarge: break
        case .extraExtraLarge: break
        case .extraExtraExtraLarge: break
        case .accessibilityMedium: break
        case .accessibilityLarge: break
        case .accessibilityExtraLarge: break
        case .accessibilityExtraExtraLarge: break
        case .accessibilityExtraExtraExtraLarge: break
        @unknown default: break
        }
    }
    _ = reference
    r.record("compiles", true)
}
