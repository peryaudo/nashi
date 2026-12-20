// SPDX-License-Identifier: Apache-2.0

// The members of UIFontDescriptor that docs/spec/UIKit/UIFontTextStyles.md needs for the bold
// variant of a text style. The rest of the class belongs to the area UIKit/UIFontDescriptor.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFontDescriptor)
open class UIFontDescriptor: NSObject, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UIFontDescriptor.init") }

    open var pointSize: CGFloat { nashiUnimplemented("UIFontDescriptor.pointSize") }
    open var postscriptName: String { nashiUnimplemented("UIFontDescriptor.postscriptName") }
    open var symbolicTraits: UIFontDescriptor.SymbolicTraits { nashiUnimplemented("UIFontDescriptor.symbolicTraits") }
    open func withSymbolicTraits(_ symbolicTraits: UIFontDescriptor.SymbolicTraits) -> UIFontDescriptor? {
        nashiUnimplemented("UIFontDescriptor.withSymbolicTraits(_:)")
    }
}

extension UIFontDescriptor {
    @frozen public struct SymbolicTraits: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt32) { nashiUnimplemented("UIFontDescriptor.SymbolicTraits.init(rawValue:)") }
        public var rawValue: UInt32 { nashiUnimplemented("UIFontDescriptor.SymbolicTraits.rawValue") }

        public static var traitItalic: SymbolicTraits { nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitItalic") }
        public static var traitBold: SymbolicTraits { nashiUnimplemented("UIFontDescriptor.SymbolicTraits.traitBold") }
    }
}
