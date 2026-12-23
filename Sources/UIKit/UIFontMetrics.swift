// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontMetrics.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

/// The line height each text style scales by in each sized content size category, smallest first
/// (docs/spec/UIKit/UIFontMetrics.md, "Scaling"). These are not all the typography page's numbers.
private let scalingLineHeights: [UIFont.TextStyle: [CGFloat]] = [
    .extraLargeTitle: [39, 40, 41, 42, 44, 46, 48, 50, 52, 54, 56, 58],
    .extraLargeTitle2: [31, 32, 33, 34, 36, 38, 40, 42, 44, 46, 48, 50],
    .largeTitle: [38, 39, 40, 41, 43, 46, 48, 52, 57, 61, 66, 70],
    .title1: [31, 32, 33, 34, 36, 38, 41, 46, 51, 57, 61, 68],
    .title2: [24, 25, 26, 28, 30, 32, 34, 41, 47, 52, 59, 66],
    .title3: [22, 23, 24, 25, 28, 30, 32, 38, 44, 51, 58, 65],
    .headline: [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 51, 62],
    .subheadline: [16, 18, 19, 20, 22, 24, 26, 31, 36, 43, 50, 58],
    .body: [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 56, 62],
    .callout: [18, 19, 20, 21, 23, 25, 28, 32, 39, 46, 52, 60],
    .footnote: [16, 16, 16, 18, 20, 22, 24, 29, 33, 40, 46, 52],
    .caption1: [13, 13, 13, 16, 19, 21, 23, 27, 32, 39, 44, 51],
    .caption2: [13, 13, 13, 13, 18, 20, 22, 25, 29, 35, 41, 48],
]

@objc(UIFontMetrics)
open class UIFontMetrics: NSObject, @unchecked Sendable {
    private static let bodyMetrics = UIFontMetrics(forTextStyle: .body)
    open class var `default`: UIFontMetrics { bodyMetrics }

    private let textStyle: UIFont.TextStyle

    public init(forTextStyle textStyle: UIFont.TextStyle) {
        self.textStyle = textStyle
        super.init()
    }

    open func scaledFont(for font: UIFont) -> UIFont {
        scaled(font, maximumPointSize: nil, traits: nil)
    }
    open func scaledFont(for font: UIFont, compatibleWith traitCollection: UITraitCollection?) -> UIFont {
        scaled(font, maximumPointSize: nil, traits: traitCollection)
    }
    open func scaledFont(for font: UIFont, maximumPointSize: CGFloat) -> UIFont {
        scaled(font, maximumPointSize: maximumPointSize, traits: nil)
    }
    open func scaledFont(
        for font: UIFont, maximumPointSize: CGFloat, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFont {
        scaled(font, maximumPointSize: maximumPointSize, traits: traitCollection)
    }

    open func scaledValue(for value: CGFloat) -> CGFloat {
        scaled(value, traits: nil)
    }
    open func scaledValue(for value: CGFloat, compatibleWith traitCollection: UITraitCollection?) -> CGFloat {
        scaled(value, traits: traitCollection)
    }

    /// `value` in the category of `traits`, to the nearest third of a point. Traits without a sized
    /// category mean the current setting, which is `large`.
    private func scaled(_ value: CGFloat, traits: UITraitCollection?) -> CGFloat {
        let large = 3
        let index = traits.flatMap { UIContentSizeCategory.sized.firstIndex(of: $0.preferredContentSizeCategory) }
        let heights = scalingLineHeights[textStyle]
        let height = heights?[index ?? large] ?? 1
        let largeHeight = heights?[large] ?? 1
        // Multiplying before dividing keeps a tie between two thirds exact.
        return (value * (height * 3) / largeHeight).rounded() / 3
    }

    private func scaled(_ font: UIFont, maximumPointSize: CGFloat?, traits: UITraitCollection?) -> UIFont {
        // docs/spec/UIKit/UIFontMetrics.md, "Ended the process".
        if font.isScaled {
            fatalError("NSInvalidArgumentException: a font returned by UIFontMetrics was scaled again")
        }
        // Only a positive maximum limits the size. A negative one still tells the result apart (U13).
        let maximum = maximumPointSize.flatMap { $0 == 0 || $0.isNaN ? nil : $0 }
        var size = scaled(font.pointSize, traits: traits).rounded()
        if let maximum, maximum > 0 { size = min(size, maximum) }
        return font.scaled(to: size, by: textStyle, maximumPointSize: maximum)
    }
}

extension UIFont.TextStyle {
    public var metrics: UIFontMetrics { UIFontMetrics(forTextStyle: self) }
}
