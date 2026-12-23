// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["bold": f.fontDescriptor.symbolicTraits.contains(.traitBold), "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_preferred_font_without_category(_ r: Recorder) {
    UITraitCollection(preferredContentSizeCategory: .extraExtraExtraLarge).performAsCurrent {
        r.record("nil", font(UIFont.preferredFont(forTextStyle: .body, compatibleWith: nil)))
        r.record("empty", font(UIFont.preferredFont(forTextStyle: .body, compatibleWith: UITraitCollection())))
        r.record("otherTrait", font(UIFont.preferredFont(forTextStyle: .body, compatibleWith: UITraitCollection(userInterfaceStyle: .dark))))
        r.record("noArgument", font(UIFont.preferredFont(forTextStyle: .body)))
    }
}
