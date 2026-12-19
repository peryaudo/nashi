// SPDX-License-Identifier: Apache-2.0

// UIColor for fixed colors, from docs/spec/UIKit/UIColor.md. The adaptable colors and the members
// that take a trait collection are in UIColor+Dynamic.swift.

internal import NashiRuntime

@objc(UIColor)
open class UIColor: NSObject, NSCopying, @unchecked Sendable {
    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("UIColor.init(red:green:blue:alpha:)")
    }

    public init(white: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("UIColor.init(white:alpha:)")
    }

    public init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
        nashiUnimplemented("UIColor.init(hue:saturation:brightness:alpha:)")
    }

    public init(cgColor: CGColor) {
        nashiUnimplemented("UIColor.init(cgColor:)")
    }

    public init(dynamicProvider: @escaping (UITraitCollection) -> UIColor) {
        nashiUnimplemented("UIColor.init(dynamicProvider:)")
    }

    open var cgColor: CGColor { nashiUnimplemented("UIColor.cgColor") }

    open func getRed(
        _ red: UnsafeMutablePointer<CGFloat>?, green: UnsafeMutablePointer<CGFloat>?,
        blue: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?
    ) -> Bool {
        nashiUnimplemented("UIColor.getRed(_:green:blue:alpha:)")
    }

    open func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        nashiUnimplemented("UIColor.getWhite(_:alpha:)")
    }

    open func getHue(
        _ hue: UnsafeMutablePointer<CGFloat>?, saturation: UnsafeMutablePointer<CGFloat>?,
        brightness: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?
    ) -> Bool {
        nashiUnimplemented("UIColor.getHue(_:saturation:brightness:alpha:)")
    }

    open func withAlphaComponent(_ alpha: CGFloat) -> UIColor {
        nashiUnimplemented("UIColor.withAlphaComponent(_:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UIColor.copy(with:)")
    }

    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("UIColor.isEqual(_:)")
    }

    open override var hash: Int { nashiUnimplemented("UIColor.hash") }

    open class var clear: UIColor { nashiUnimplemented("UIColor.clear") }
    open class var black: UIColor { nashiUnimplemented("UIColor.black") }
    open class var blue: UIColor { nashiUnimplemented("UIColor.blue") }
    open class var brown: UIColor { nashiUnimplemented("UIColor.brown") }
    open class var cyan: UIColor { nashiUnimplemented("UIColor.cyan") }
    open class var darkGray: UIColor { nashiUnimplemented("UIColor.darkGray") }
    open class var gray: UIColor { nashiUnimplemented("UIColor.gray") }
    open class var green: UIColor { nashiUnimplemented("UIColor.green") }
    open class var lightGray: UIColor { nashiUnimplemented("UIColor.lightGray") }
    open class var magenta: UIColor { nashiUnimplemented("UIColor.magenta") }
    open class var orange: UIColor { nashiUnimplemented("UIColor.orange") }
    open class var purple: UIColor { nashiUnimplemented("UIColor.purple") }
    open class var red: UIColor { nashiUnimplemented("UIColor.red") }
    open class var white: UIColor { nashiUnimplemented("UIColor.white") }
    open class var yellow: UIColor { nashiUnimplemented("UIColor.yellow") }
    open class var darkText: UIColor { nashiUnimplemented("UIColor.darkText") }
    open class var lightText: UIColor { nashiUnimplemented("UIColor.lightText") }
}
