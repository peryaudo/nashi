// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["bold": f.fontDescriptor.symbolicTraits.contains(.traitBold), "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_preferred_font_unspecified_category(_ r: Recorder) {
    UITraitCollection(preferredContentSizeCategory: .accessibilityMedium).performAsCurrent {
        let traits = UITraitCollection(preferredContentSizeCategory: .unspecified)
        r.record("body", font(UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)))
        r.record("title1", font(UIFont.preferredFont(forTextStyle: .title1, compatibleWith: traits)))
    }
}
