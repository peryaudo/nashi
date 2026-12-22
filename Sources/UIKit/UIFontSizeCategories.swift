// SPDX-License-Identifier: Apache-2.0

import Foundation
internal import NashiRuntime

/// Point size and line height (the page's "leading") of each text style in each content size category, from
/// https://developer.apple.com/design/human-interface-guidelines/typography (iOS, iPadOS Dynamic Type sizes).
/// The columns are xSmall, Small, Medium, Large, xLarge, xxLarge, xxxLarge and AX1 to AX5.
private let textStyleSizes: [UIFont.TextStyle: [(CGFloat, CGFloat)]] = [
    .largeTitle: [(31, 38), (32, 39), (33, 40), (34, 41), (36, 43), (38, 46), (40, 48), (44, 52), (48, 57), (52, 61), (56, 66), (60, 70)],
    .title1: [(25, 31), (26, 32), (27, 33), (28, 34), (30, 37), (32, 39), (34, 41), (38, 46), (43, 51), (48, 57), (53, 62), (58, 68)],
    .title2: [(19, 24), (20, 25), (21, 26), (22, 28), (24, 30), (26, 32), (28, 34), (34, 41), (39, 47), (44, 52), (50, 59), (56, 66)],
    .title3: [(17, 22), (18, 23), (19, 24), (20, 25), (22, 28), (24, 30), (26, 32), (31, 38), (37, 44), (43, 51), (49, 58), (55, 65)],
    .headline: [(14, 19), (15, 20), (16, 21), (17, 22), (19, 24), (21, 26), (23, 29), (28, 34), (33, 40), (40, 48), (47, 56), (53, 62)],
    .body: [(14, 19), (15, 20), (16, 21), (17, 22), (19, 24), (21, 26), (23, 29), (28, 34), (33, 40), (40, 48), (47, 56), (53, 62)],
    .callout: [(13, 18), (14, 19), (15, 20), (16, 21), (18, 23), (20, 25), (22, 28), (26, 32), (32, 39), (38, 46), (44, 52), (51, 60)],
    .subheadline: [(12, 16), (13, 18), (14, 19), (15, 20), (17, 22), (19, 24), (21, 28), (25, 31), (30, 37), (36, 43), (42, 50), (49, 58)],
    .footnote: [(12, 16), (12, 16), (12, 16), (13, 18), (15, 20), (17, 22), (19, 24), (23, 29), (27, 33), (33, 40), (38, 46), (44, 52)],
    .caption1: [(11, 13), (11, 13), (11, 13), (12, 16), (14, 19), (16, 21), (18, 23), (22, 28), (26, 32), (32, 39), (37, 44), (43, 51)],
    .caption2: [(11, 13), (11, 13), (11, 13), (11, 13), (13, 18), (15, 20), (17, 22), (20, 25), (24, 30), (29, 35), (34, 41), (40, 48)],
]

extension UIFont.TextStyle {
    /// The default content size category, whose metrics the oracle records.
    static let largeCategory = 3

    /// The size and `UIFont.leading` of this style in the category at `category` in the order above.
    func metrics(category: Int) -> (size: CGFloat, leading: CGFloat)? {
        if category == Self.largeCategory { return metricsAtDefaultSize }
        guard let (size, lineHeight) = textStyleSizes[self]?[category] else { return nil }
        // The system font's ascender and descender are 1950 and 494 of 2048 units (UIFontTextStyles S5).
        return (size, lineHeight - size * (1950 + 494) / 2048)
    }
}

/// SwiftUI's text styles follow its `sizeCategory` environment value.
@_silgen_name("_NashiPreferredFont")
@usableFromInline
internal func nashiPreferredFont(forTextStyle style: UIFont.TextStyle, category: Int) -> UIFont {
    guard let metrics = style.metrics(category: category) else {
        nashiUnimplemented("UIFont.preferredFont(forTextStyle:compatibleWith:)")
    }
    return UIFont.system(size: metrics.size, weight: style.baseWeight, style: style, category: category)
}
