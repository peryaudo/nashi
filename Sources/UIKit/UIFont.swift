// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIFontTextStyles.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@objc(UIFont)
open class UIFont: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    public init?(name fontName: String, size fontSize: CGFloat) { nashiUnimplemented("UIFont.init(name:size:)") }
    public init(descriptor: UIFontDescriptor, size pointSize: CGFloat) { nashiUnimplemented("UIFont.init(descriptor:size:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIFont.init(coder:)") }

    open class func preferredFont(forTextStyle style: UIFont.TextStyle) -> UIFont { nashiUnimplemented("UIFont.preferredFont(forTextStyle:)") }
    open class func preferredFont(
        forTextStyle style: UIFont.TextStyle, compatibleWith traitCollection: UITraitCollection?
    ) -> UIFont { nashiUnimplemented("UIFont.preferredFont(forTextStyle:compatibleWith:)") }
    open class func systemFont(ofSize fontSize: CGFloat) -> UIFont { nashiUnimplemented("UIFont.systemFont(ofSize:)") }
    open class func systemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont { nashiUnimplemented("UIFont.systemFont(ofSize:weight:)") }
    open class func systemFont(
        ofSize fontSize: CGFloat, weight: UIFont.Weight, width: UIFont.Width
    ) -> UIFont { nashiUnimplemented("UIFont.systemFont(ofSize:weight:width:)") }
    open class func boldSystemFont(ofSize fontSize: CGFloat) -> UIFont { nashiUnimplemented("UIFont.boldSystemFont(ofSize:)") }
    open class func italicSystemFont(ofSize fontSize: CGFloat) -> UIFont { nashiUnimplemented("UIFont.italicSystemFont(ofSize:)") }
    open class func monospacedSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        nashiUnimplemented("UIFont.monospacedSystemFont(ofSize:weight:)")
    }
    open class func monospacedDigitSystemFont(ofSize fontSize: CGFloat, weight: UIFont.Weight) -> UIFont {
        nashiUnimplemented("UIFont.monospacedDigitSystemFont(ofSize:weight:)")
    }
    open func withSize(_ fontSize: CGFloat) -> UIFont { nashiUnimplemented("UIFont.withSize(_:)") }

    open class var familyNames: [String] { nashiUnimplemented("UIFont.familyNames") }
    open class func fontNames(forFamilyName familyName: String) -> [String] { nashiUnimplemented("UIFont.fontNames(forFamilyName:)") }
    open var familyName: String { nashiUnimplemented("UIFont.familyName") }
    open var fontName: String { nashiUnimplemented("UIFont.fontName") }

    open var pointSize: CGFloat { nashiUnimplemented("UIFont.pointSize") }
    open var ascender: CGFloat { nashiUnimplemented("UIFont.ascender") }
    open var descender: CGFloat { nashiUnimplemented("UIFont.descender") }
    open var leading: CGFloat { nashiUnimplemented("UIFont.leading") }
    open var capHeight: CGFloat { nashiUnimplemented("UIFont.capHeight") }
    open var xHeight: CGFloat { nashiUnimplemented("UIFont.xHeight") }
    open var lineHeight: CGFloat { nashiUnimplemented("UIFont.lineHeight") }

    open class var labelFontSize: CGFloat { nashiUnimplemented("UIFont.labelFontSize") }
    open class var buttonFontSize: CGFloat { nashiUnimplemented("UIFont.buttonFontSize") }
    open class var smallSystemFontSize: CGFloat { nashiUnimplemented("UIFont.smallSystemFontSize") }
    open class var systemFontSize: CGFloat { nashiUnimplemented("UIFont.systemFontSize") }
    open var fontDescriptor: UIFontDescriptor { nashiUnimplemented("UIFont.fontDescriptor") }

    open class var supportsSecureCoding: Bool { nashiUnimplemented("UIFont.supportsSecureCoding") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("UIFont.encode(with:)") }
    open func copy(with zone: NSZone? = nil) -> Any { nashiUnimplemented("UIFont.copy(with:)") }
    open override func isEqual(_ object: Any?) -> Bool { nashiUnimplemented("UIFont.isEqual(_:)") }
    open override var hash: Int { nashiUnimplemented("UIFont.hash") }
}

extension UIFont {
    public struct TextStyle: RawRepresentable, Hashable, Sendable {
        public init(rawValue: String) { nashiUnimplemented("UIFont.TextStyle.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UIFont.TextStyle.rawValue") }

        public static var extraLargeTitle: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.extraLargeTitle") }
        public static var extraLargeTitle2: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.extraLargeTitle2") }
        public static var largeTitle: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.largeTitle") }
        public static var title1: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.title1") }
        public static var title2: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.title2") }
        public static var title3: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.title3") }
        public static var headline: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.headline") }
        public static var subheadline: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.subheadline") }
        public static var body: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.body") }
        public static var callout: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.callout") }
        public static var footnote: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.footnote") }
        public static var caption1: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.caption1") }
        public static var caption2: UIFont.TextStyle { nashiUnimplemented("UIFont.TextStyle.caption2") }
    }

    @frozen public struct Weight: RawRepresentable, Hashable, Comparable, Sendable, BitwiseCopyable {
        public init(_ rawValue: CGFloat) { nashiUnimplemented("UIFont.Weight.init(_:)") }
        public init(rawValue: CGFloat) { nashiUnimplemented("UIFont.Weight.init(rawValue:)") }
        public var rawValue: CGFloat { nashiUnimplemented("UIFont.Weight.rawValue") }
        public static func < (lhs: UIFont.Weight, rhs: UIFont.Weight) -> Bool { nashiUnimplemented("UIFont.Weight.<(_:_:)") }

        public static var ultraLight: UIFont.Weight { nashiUnimplemented("UIFont.Weight.ultraLight") }
        public static var thin: UIFont.Weight { nashiUnimplemented("UIFont.Weight.thin") }
        public static var light: UIFont.Weight { nashiUnimplemented("UIFont.Weight.light") }
        public static var regular: UIFont.Weight { nashiUnimplemented("UIFont.Weight.regular") }
        public static var medium: UIFont.Weight { nashiUnimplemented("UIFont.Weight.medium") }
        public static var semibold: UIFont.Weight { nashiUnimplemented("UIFont.Weight.semibold") }
        public static var bold: UIFont.Weight { nashiUnimplemented("UIFont.Weight.bold") }
        public static var heavy: UIFont.Weight { nashiUnimplemented("UIFont.Weight.heavy") }
        public static var black: UIFont.Weight { nashiUnimplemented("UIFont.Weight.black") }
    }

    @frozen public struct Width: RawRepresentable, Hashable, Comparable, Sendable, BitwiseCopyable {
        public init(_ rawValue: CGFloat) { nashiUnimplemented("UIFont.Width.init(_:)") }
        public init(rawValue: CGFloat) { nashiUnimplemented("UIFont.Width.init(rawValue:)") }
        public var rawValue: CGFloat { nashiUnimplemented("UIFont.Width.rawValue") }
        public static func < (lhs: UIFont.Width, rhs: UIFont.Width) -> Bool { nashiUnimplemented("UIFont.Width.<(_:_:)") }

        public static var compressed: UIFont.Width { nashiUnimplemented("UIFont.Width.compressed") }
        public static var condensed: UIFont.Width { nashiUnimplemented("UIFont.Width.condensed") }
        public static var standard: UIFont.Width { nashiUnimplemented("UIFont.Width.standard") }
        public static var expanded: UIFont.Width { nashiUnimplemented("UIFont.Width.expanded") }
    }
}

extension NSAttributedString.Key {
    public static var font: NSAttributedString.Key { nashiUnimplemented("NSAttributedString.Key.font") }
}

extension NSString {
    public func size(withAttributes attrs: [NSAttributedString.Key: Any]? = nil) -> CGSize {
        nashiUnimplemented("NSString.size(withAttributes:)")
    }
}
