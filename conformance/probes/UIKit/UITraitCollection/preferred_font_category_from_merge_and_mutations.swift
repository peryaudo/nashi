// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["bold": f.fontDescriptor.symbolicTraits.contains(.traitBold), "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_preferred_font_category_from_merge_and_mutations(_ r: Recorder) {
    let merged = UITraitCollection(traitsFrom: [
        UITraitCollection(preferredContentSizeCategory: .small),
        UITraitCollection(preferredContentSizeCategory: .extraExtraLarge),
        UITraitCollection(userInterfaceStyle: .dark)
    ])
    let made = UITraitCollection { $0.preferredContentSizeCategory = .accessibilityExtraLarge }
    r.record("merged", font(UIFont.preferredFont(forTextStyle: .headline, compatibleWith: merged)))
    r.record("made", font(UIFont.preferredFont(forTextStyle: .footnote, compatibleWith: made)))
}
