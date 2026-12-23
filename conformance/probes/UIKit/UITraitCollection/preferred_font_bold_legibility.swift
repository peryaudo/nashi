// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func font(_ f: UIFont) -> [String: Any] {
    ["name": f.fontName, "pointSize": Double(f.pointSize), "lineHeight": Double(f.lineHeight)]
}

@MainActor
func probe_UIKit_UITraitCollection_preferred_font_bold_legibility(_ r: Recorder) {
    let bold = UITraitCollection(traitsFrom: [
        UITraitCollection(preferredContentSizeCategory: .large),
        UITraitCollection(legibilityWeight: .bold)
    ])
    r.record("body", font(UIFont.preferredFont(forTextStyle: .body, compatibleWith: bold)))
    r.record("headline", font(UIFont.preferredFont(forTextStyle: .headline, compatibleWith: bold)))
    r.record("title1", font(UIFont.preferredFont(forTextStyle: .title1, compatibleWith: bold)))
}
