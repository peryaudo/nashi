// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit


@MainActor
func probe_SwiftUI_EnvironmentTraits_content_sizes_membership(_ r: Recorder) {
    let declared: [ContentSizeCategory] = [.extraSmall, .small, .medium, .large, .extraLarge, .extraExtraLarge, .extraExtraExtraLarge, .accessibilityMedium, .accessibilityLarge, .accessibilityExtraLarge, .accessibilityExtraExtraLarge, .accessibilityExtraExtraExtraLarge]
    let values = Array(ContentSizeCategory.allCases)
    r.record("positions", declared.map { values.firstIndex(of: $0) ?? -1 })
    r.record("uniqueCount", Set(values).count)
}
