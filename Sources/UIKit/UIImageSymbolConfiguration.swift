// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import NashiRuntime

// docs/spec/UIKit/SymbolLookup.md.
extension UIImage {
    open class SymbolConfiguration: Configuration, @unchecked Sendable {
        public convenience init(pointSize: CGFloat) { nashiUnimplemented("UIImage.SymbolConfiguration.init(pointSize:)") }
        public convenience init(pointSize: CGFloat, weight: SymbolWeight) { nashiUnimplemented("UIImage.SymbolConfiguration.init(pointSize:weight:)") }
        public convenience init(pointSize: CGFloat, weight: SymbolWeight, scale: SymbolScale) { nashiUnimplemented("UIImage.SymbolConfiguration.init(pointSize:weight:scale:)") }
        public convenience init(scale: SymbolScale) { nashiUnimplemented("UIImage.SymbolConfiguration.init(scale:)") }
        public convenience init(textStyle: UIFont.TextStyle) { nashiUnimplemented("UIImage.SymbolConfiguration.init(textStyle:)") }
        public convenience init(textStyle: UIFont.TextStyle, scale: SymbolScale) { nashiUnimplemented("UIImage.SymbolConfiguration.init(textStyle:scale:)") }
        public convenience init(weight: SymbolWeight) { nashiUnimplemented("UIImage.SymbolConfiguration.init(weight:)") }
        public convenience init(font: UIFont) { nashiUnimplemented("UIImage.SymbolConfiguration.init(font:)") }
        public convenience init(font: UIFont, scale: SymbolScale) { nashiUnimplemented("UIImage.SymbolConfiguration.init(font:scale:)") }
        public convenience init(hierarchicalColor: UIColor) { nashiUnimplemented("UIImage.SymbolConfiguration.init(hierarchicalColor:)") }
        public convenience init(paletteColors: [UIColor]) { nashiUnimplemented("UIImage.SymbolConfiguration.init(paletteColors:)") }
        public convenience init(colorRenderingMode mode: SymbolColorRenderingMode) { nashiUnimplemented("UIImage.SymbolConfiguration.init(colorRenderingMode:)") }
        public convenience init(variableValueMode: SymbolVariableValueMode) { nashiUnimplemented("UIImage.SymbolConfiguration.init(variableValueMode:)") }

        open class var unspecified: SymbolConfiguration { nashiUnimplemented("UIImage.SymbolConfiguration.unspecified") }
        open class func preferringMulticolor() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.preferringMulticolor()") }
        open class func preferringMonochrome() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.preferringMonochrome()") }

        open func configurationWithoutPointSizeAndWeight() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.configurationWithoutPointSizeAndWeight()") }
        open func configurationWithoutScale() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.configurationWithoutScale()") }
        open func configurationWithoutTextStyle() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.configurationWithoutTextStyle()") }
        open func configurationWithoutWeight() -> Self { nashiUnimplemented("UIImage.SymbolConfiguration.configurationWithoutWeight()") }
        open func isEqual(to otherConfiguration: SymbolConfiguration?) -> Bool { nashiUnimplemented("UIImage.SymbolConfiguration.isEqual(to:)") }
    }

    // Raw values: docs/spec/UIKit/SymbolLookup.md, U14.
    @frozen public enum SymbolScale: Int, Sendable, BitwiseCopyable {
        case `default` = -1
        case unspecified = 0
        case small = 1
        case medium = 2
        case large = 3
    }

    @frozen public enum SymbolWeight: Int, Sendable, BitwiseCopyable {
        case unspecified = 0
        case ultraLight = 1
        case thin = 2
        case light = 3
        case regular = 4
        case medium = 5
        case semibold = 6
        case bold = 7
        case heavy = 8
        case black = 9

        public func fontWeight() -> UIFont.Weight { nashiUnimplemented("UIImage.SymbolWeight.fontWeight()") }
    }

    @frozen public enum SymbolColorRenderingMode: Int, Sendable, BitwiseCopyable {
        case automatic = 0
        case flat = 1
        case gradient = 2
    }

    @frozen public enum SymbolVariableValueMode: Int, Sendable, BitwiseCopyable {
        case automatic = 0
        case color = 1
        case draw = 2
    }
}

extension UIFont.Weight {
    public func symbolWeight() -> UIImage.SymbolWeight { nashiUnimplemented("UIFont.Weight.symbolWeight()") }
}
