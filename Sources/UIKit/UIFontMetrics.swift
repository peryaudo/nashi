// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontMetrics.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFontMetrics)
open class UIFontMetrics: NSObject, @unchecked Sendable {
    open class var `default`: UIFontMetrics { nashiUnimplemented("UIFontMetrics.default") }

    public init(forTextStyle textStyle: UIFont.TextStyle) {
        nashiUnimplemented("UIFontMetrics.init(forTextStyle:)")
    }

    open func scaledFont(for font: UIFont) -> UIFont {
        nashiUnimplemented("UIFontMetrics.scaledFont(for:)")
    }
    open func scaledFont(for font: UIFont, compatibleWith traitCollection: UITraitCollection?) -> UIFont {
        nashiUnimplemented("UIFontMetrics.scaledFont(for:compatibleWith:)")
    }
    open func scaledFont(for font: UIFont, maximumPointSize: CGFloat) -> UIFont {
        nashiUnimplemented("UIFontMetrics.scaledFont(for:maximumPointSize:)")
    }
    open func scaledFont(
        for font: UIFont, maximumPointSize: CGFloat, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFont {
        nashiUnimplemented("UIFontMetrics.scaledFont(for:maximumPointSize:compatibleWith:)")
    }

    open func scaledValue(for value: CGFloat) -> CGFloat {
        nashiUnimplemented("UIFontMetrics.scaledValue(for:)")
    }
    open func scaledValue(for value: CGFloat, compatibleWith traitCollection: UITraitCollection?) -> CGFloat {
        nashiUnimplemented("UIFontMetrics.scaledValue(for:compatibleWith:)")
    }
}

extension UIFont.TextStyle {
    public var metrics: UIFontMetrics { nashiUnimplemented("UIFont.TextStyle.metrics") }
}
