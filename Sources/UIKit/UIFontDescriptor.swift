// SPDX-License-Identifier: Apache-2.0

// The members of UIFontDescriptor that docs/spec/UIKit/UIFontTextStyles.md needs for the bold
// variant of a text style. The rest of the class belongs to the area UIKit/UIFontDescriptor.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFontDescriptor)
open class UIFontDescriptor: NSObject, @unchecked Sendable {
    internal let font: UIFont

    internal init(font: UIFont) {
        self.font = font
        super.init()
    }

    open var pointSize: CGFloat { font.pointSize }
    open var postscriptName: String { font.fontName }
    open var symbolicTraits: UIFontDescriptor.SymbolicTraits { font.weight >= .semibold ? .traitBold : [] }
    open func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        guard symbolicTraits.subtracting(.traitBold).isEmpty else { return nil }
        let bold = symbolicTraits.contains(.traitBold)
        if bold == (font.weight >= .semibold) { return self }
        return UIFontDescriptor(font: UIFont.system(size: font.pointSize, weight: bold ? .semibold : .regular, style: font.style))
    }
}

extension UIFontDescriptor {
    @frozen public struct SymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { self.rawValue = rawValue }
        public let rawValue: UInt32

        public static var traitItalic: SymbolicTraits { SymbolicTraits(rawValue: 1) }
        public static var traitBold: SymbolicTraits { SymbolicTraits(rawValue: 2) }
    }
}
