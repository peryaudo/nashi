// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["bold": f.fontDescriptor.symbolicTraits.contains(.traitBold), "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_ochre_pinnacle_drifter(_ r: Recorder) {
    UITraitCollection(preferredContentSizeCategory: .extraLarge).performAsCurrent {
        let traits = UITraitCollection(horizontalSizeClass: .compact)
        r.record("subheadline", font(UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: traits)))
        r.record("title3", font(UIFont.preferredFont(forTextStyle: .title3, compatibleWith: UITraitCollection(preferredContentSizeCategory: .unspecified))))
    }
}
