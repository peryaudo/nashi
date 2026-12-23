// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

private func number(_ value: Any?) -> Double {
    if let weight = value as? UIFont.Weight { return Double(weight.rawValue) }
    if let float = value as? CGFloat { return Double(float) }
    if let double = value as? Double { return double }
    if let number = value as? NSNumber { return number.doubleValue }
    return -999
}

private func font(_ f: UIFont) -> [String: Any] {
    let traits = f.fontDescriptor.object(forKey: .traits) as? [UIFontDescriptor.TraitKey: Any]
    return [
        "bold": f.fontDescriptor.symbolicTraits.contains(.traitBold),
        "weight": number(traits?[.weight]),
        "pointSize": Double(f.pointSize),
        "lineHeight": Double(f.lineHeight),
        "ascender": Double(f.ascender),
        "descender": Double(f.descender),
        "leading": Double(f.leading)
    ]
}

@MainActor
func probe_UIKit_UITraitCollection_preferred_font_bold_legibility(_ r: Recorder) {
    let bold = UITraitCollection(traitsFrom: [
        UITraitCollection(preferredContentSizeCategory: .large),
        UITraitCollection(legibilityWeight: .bold)
    ])
    let styles: [(String, UIFont.TextStyle)] = [
        ("largeTitle", .largeTitle), ("title1", .title1), ("title2", .title2), ("title3", .title3),
        ("headline", .headline), ("subheadline", .subheadline), ("body", .body), ("callout", .callout),
        ("footnote", .footnote), ("caption1", .caption1), ("caption2", .caption2),
        ("extraLargeTitle", .extraLargeTitle), ("extraLargeTitle2", .extraLargeTitle2)
    ]
    for (name, style) in styles {
        r.record(name, font(UIFont.preferredFont(forTextStyle: style, compatibleWith: bold)))
    }
}
