// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["bold": f.fontDescriptor.symbolicTraits.contains(.traitBold), "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_pebble_orchid_junction(_ r: Recorder) {
    let small = UITraitCollection(preferredContentSizeCategory: .extraSmall)
    r.record("callout", font(UIFont.preferredFont(forTextStyle: .callout, compatibleWith: small)))
    let bold = UITraitCollection { $0.legibilityWeight = .bold; $0.preferredContentSizeCategory = .extraExtraLarge }
    r.record("subheadline", font(UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: bold)))
    UITraitCollection(preferredContentSizeCategory: .small).performAsCurrent {
        r.record("caption", font(UIFont.preferredFont(forTextStyle: .caption2, compatibleWith: nil)))
    }
}
