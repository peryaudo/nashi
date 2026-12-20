// SPDX-License-Identifier: Apache-2.0

// The members of UIFontDescriptor that docs/spec/UIKit/UIFontTextStyles.md needs for the bold
// variant of a text style. The rest of the class belongs to the area UIKit/UIFontDescriptor.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFontDescriptor)
open class UIFontDescriptor: NSObject, @unchecked Sendable {
    internal let font: UIFont
    private let convertedTraits: SymbolicTraits?

    internal init(font: UIFont, convertedTraits: SymbolicTraits? = nil) {
        self.font = font
        self.convertedTraits = convertedTraits
        super.init()
    }

    open var pointSize: CGFloat { font.pointSize }
    open var postscriptName: String { font.fontName }
    open var symbolicTraits: UIFontDescriptor.SymbolicTraits { convertedTraits ?? font.traits }
    open func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        guard symbolicTraits.subtracting([.traitBold, .traitItalic]).isEmpty else {
            nashiUnimplemented("UIFontDescriptor.withSymbolicTraits(_:)")
        }
        guard let variant = font.withTraits(symbolicTraits) else { return nil }
        var traits = variant.traits
        // S21: the intermediate system descriptor carries bit 14,
        // except for the large-title italic conversion.
        if font.isSystem && !(font.style == .largeTitle && symbolicTraits == .traitItalic) {
            traits.formUnion(SymbolicTraits(rawValue: 1 << 14))
        }
        return UIFontDescriptor(font: variant, convertedTraits: traits)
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
