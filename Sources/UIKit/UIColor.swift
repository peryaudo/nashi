// SPDX-License-Identifier: Apache-2.0

// UIColor from docs/spec/UIKit/UIColor.md. System color properties are in UIColor+Dynamic.swift.

internal import NashiRuntime
internal import Glibc

@objc(UIColor)
open class UIColor: NSObject, NSCopying, @unchecked Sendable {
    private let quartz: CGColor?
    private let native: Bool
    private let componentAlpha: CGFloat
    private var dynamicProvider: ((UITraitCollection) -> UIColor)?

    public override init() {
        quartz = nil
        native = false
        componentAlpha = 0
        _ = servesCoreText
        super.init()
    }

    private static func clampedAlpha(_ alpha: CGFloat) -> CGFloat {
        if alpha < 0 { return 0 }
        if alpha > 1 { return 1 }
        return alpha
    }

    private static func makeColor(_ space: CFString, _ components: [CGFloat]) -> CGColor {
        components.withUnsafeBufferPointer {
            CGColor(colorSpace: CGColorSpace(name: space)!, components: $0.baseAddress!)!
        }
    }

    public init(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        quartz = Self.makeColor(CGColorSpace.extendedSRGB, [red, green, blue, alpha])
        native = true
        componentAlpha = Self.clampedAlpha(alpha)
        _ = servesCoreText
        super.init()
    }

    public convenience init?(named name: String) {
        guard let variants = Self.namedVariants(name, in: .main) else { return nil }
        guard let dark = variants.dark else {
            self.init(cgColor: variants.any)
            return
        }
        let colors = (any: UIColor(cgColor: variants.any), dark: UIColor(cgColor: dark))
        self.init(dynamicProvider: { $0.userInterfaceStyle == .dark ? colors.dark : colors.any })
    }

    /// The color set `name` of `bundle`, as `init(named:)` reads the main bundle's.
    package static func nashiNamed(_ name: String, in bundle: Bundle) -> UIColor? {
        guard let variants = namedVariants(name, in: bundle) else { return nil }
        guard let dark = variants.dark else { return UIColor(cgColor: variants.any) }
        let colors = (any: UIColor(cgColor: variants.any), dark: UIColor(cgColor: dark))
        return UIColor { $0.userInterfaceStyle == .dark ? colors.dark : colors.any }
    }

    private static func namedVariants(_ name: String, in bundle: Bundle) -> (any: CGColor, dark: CGColor?)? {
        // See docs/spec/nashi/Resources.md for the compiled color record format.
        guard !name.isEmpty, !name.contains("/"), !name.contains("\0"),
              let url = bundle.url(forResource: name, withExtension: "plist", subdirectory: "NashiColors"),
              let data = try? Data(contentsOf: url),
              let record = try? PropertyListDecoder().decode(NamedColorRecord.self, from: data),
              let any = namedColor(record.colorSpace, record.components) else { return nil }
        guard let variant = record.dark else { return (any, nil) }
        guard let dark = namedColor(variant.colorSpace, variant.components) else { return nil }
        return (any, dark)
    }

    private static func namedColor(_ space: String, _ components: [Double]) -> CGColor? {
        guard space == "srgb", components.count == 4,
              components.allSatisfy({ $0.isFinite && (0...1).contains($0) }) else { return nil }
        return makeColor(CGColorSpace.sRGB, components.map { CGFloat($0) })
    }

    private struct NamedColorRecord: Decodable {
        struct Variant: Decodable {
            let colorSpace: String
            let components: [Double]
        }
        let colorSpace: String
        let components: [Double]
        let dark: Variant?
    }

    public init(white: CGFloat, alpha: CGFloat) {
        quartz = Self.makeColor(CGColorSpace.extendedGray, [white, alpha])
        native = true
        componentAlpha = Self.clampedAlpha(alpha)
        _ = servesCoreText
        super.init()
    }

    public init(hue: CGFloat, saturation: CGFloat, brightness: CGFloat, alpha: CGFloat) {
        let h: CGFloat
        if hue.isFinite {
            h = hue.truncatingRemainder(dividingBy: 1) * 6
        } else {
            h = CGFloat(sign: hue.sign, exponent: 0, significand: .nan)
        }
        let v = brightness
        let s = saturation
        var rgb: [CGFloat] = [0, 0, 0]
        if h.isNaN || h > -1 {
            let sector = h.isNaN ? 0 : Int(h)
            let f = h - CGFloat(sector)
            let p = v * (1 - s)
            let q = v * (1 - s * f)
            let t = h.isNaN ? h : v * (1 - s * (1 - f))
            switch sector {
            case 0: rgb = [v, t, p]
            case 1: rgb = [q, v, p]
            case 2: rgb = [p, v, t]
            case 3: rgb = [p, q, v]
            case 4: rgb = [t, p, v]
            case 5: rgb = [v, p, q]
            default: break
            }
        }
        quartz = Self.makeColor(CGColorSpace.extendedSRGB, rgb + [alpha])
        native = true
        componentAlpha = Self.clampedAlpha(alpha)
        _ = servesCoreText
        super.init()
    }

    public init(cgColor: CGColor) {
        let name = cgColor.colorSpace?.name
        native = name == CGColorSpace.extendedSRGB || name == CGColorSpace.extendedGray
        quartz = native ? Self.makeColor(name!, cgColor.components!) : cgColor
        componentAlpha = cgColor.alpha
        _ = servesCoreText
        super.init()
    }

    public init(dynamicProvider: @escaping (UITraitCollection) -> UIColor) {
        quartz = nil
        native = false
        componentAlpha = 0
        self.dynamicProvider = dynamicProvider
        _ = servesCoreText
        super.init()
    }

    package var isDynamic: Bool { dynamicProvider != nil }

    public func resolvedColor(with traitCollection: UITraitCollection) -> UIColor {
        var resolved: UIColor = self
        while let provider = resolved.dynamicProvider {
            resolved = provider(traitCollection)
        }
        return resolved
    }

    open var cgColor: CGColor {
        if dynamicProvider != nil {
            return resolvedColor(with: .current).cgColor
        }
        guard let quartz else { preconditionFailure("UIColor has no color space") }
        return quartz
    }

    private func rgbComponents() -> [CGFloat]? {
        guard let quartz, let space = quartz.colorSpace, let values = quartz.components else { return nil }
        switch space.name {
        case CGColorSpace.extendedSRGB, CGColorSpace.sRGB: return values
        case CGColorSpace.extendedGray: return [values[0], values[0], values[0], quartz.alpha]
        case "kCGColorSpaceDeviceGray", CGColorSpace.genericGrayGamma2_2:
            let gray = Float(values[0])
            let encoded: Float
            if gray <= 0.04045 {
                encoded = gray
            } else {
                let base = Float(0.055 / 1.055).addingProduct(Float(1 / 1.055), gray)
                let linear = Float(pow(Double(base), Double(Float(2.4))))
                let power = Float(pow(Double(linear), Double(1 / Float(2.4))))
                encoded = power / Float(1 / 1.055) - 0.055
            }
            let component = CGFloat(encoded)
            return [component, component, component, quartz.alpha]
        default:
            return quartz.converted(to: CGColorSpace(name: CGColorSpace.extendedSRGB)!,
                                    intent: .defaultIntent, options: nil)?.components
        }
    }

    // The components' luminance under the sRGB weights for a D50 white, at 0.8 of the alpha
    // (docs/spec/UIKit/UIViewController.md, "Tint behind a sheet").
    // A dynamic color stays dynamic; its dark variant, not observed, is left as it is.
    internal var dimmedTint: UIColor {
        if dynamicProvider != nil {
            return UIColor { traits in
                let resolved = self.resolvedColor(with: traits)
                return traits.userInterfaceStyle == .dark ? resolved : resolved.dimmedTint
            }
        }
        guard let values = rgbComponents() else {
            nashiUnimplemented("UIView.tintColor dimmed from a color without RGB components")
        }
        func linear(_ value: CGFloat) -> Double {
            let magnitude = abs(Double(value))
            let result = magnitude <= 0.04045 ? magnitude / 12.92 : pow((magnitude + 0.055) / 1.055, 2.4)
            return value < 0 ? -result : result
        }
        let luminance = 0.2225045 * linear(values[0]) + 0.7168786 * linear(values[1]) + 0.0606169 * linear(values[2])
        let magnitude = abs(luminance)
        let encoded = magnitude <= 0.0031308 ? magnitude * 12.92 : 1.055 * pow(magnitude, 1 / 2.4) - 0.055
        let gray = CGFloat(luminance < 0 ? -encoded : encoded)
        return UIColor(red: gray, green: gray, blue: gray, alpha: componentAlpha * 0.8)
    }

    open func getRed(
        _ red: UnsafeMutablePointer<CGFloat>?, green: UnsafeMutablePointer<CGFloat>?,
        blue: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?
    ) -> Bool {
        if dynamicProvider != nil {
            return resolvedColor(with: .current).getRed(red, green: green, blue: blue, alpha: alpha)
        }
        guard let values = rgbComponents() else { return false }
        red?.pointee = values[0]
        green?.pointee = values[1]
        blue?.pointee = values[2]
        alpha?.pointee = componentAlpha
        return true
    }

    open func getWhite(_ white: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?) -> Bool {
        if dynamicProvider != nil { nashiUnimplemented("UIColor.getWhite for current traits") }
        guard let quartz, let space = quartz.colorSpace, let values = quartz.components else { return false }
        let gray: CGFloat
        switch space.name {
        case CGColorSpace.extendedGray, CGColorSpace.genericGrayGamma2_2: gray = values[0]
        case "kCGColorSpaceDeviceGray": gray = CGFloat(Float(values[0]))
        default:
            guard let converted = quartz.converted(to: CGColorSpace(name: CGColorSpace.extendedGray)!,
                                                   intent: .defaultIntent, options: nil),
                  let components = converted.components else { return false }
            gray = components[0]
        }
        white?.pointee = gray
        alpha?.pointee = componentAlpha
        return true
    }

    open func getHue(
        _ hue: UnsafeMutablePointer<CGFloat>?, saturation: UnsafeMutablePointer<CGFloat>?,
        brightness: UnsafeMutablePointer<CGFloat>?, alpha: UnsafeMutablePointer<CGFloat>?
    ) -> Bool {
        if dynamicProvider != nil { nashiUnimplemented("UIColor.getHue for current traits") }
        guard let values = rgbComponents() else { return false }
        let r = values[0], g = values[1], b = values[2]
        // Select the maximum channel first, then compare the two remaining channels.
        let high: CGFloat
        let low: CGFloat
        if r >= g && r >= b {
            high = r
            low = g > b ? b : g
        } else if g >= r && g >= b {
            high = g
            low = r > b ? b : r
        } else {
            high = b
            low = r > g ? g : r
        }
        let delta = high - low
        var h: CGFloat = 0
        var s: CGFloat = 0
        let achromaticGray = quartz?.colorSpace?.model == .monochrome && high == low
        if high > 0 && delta != 0 && !achromaticGray {
            s = delta / high
            func distance(_ component: CGFloat) -> CGFloat {
                if high.isFinite && delta == .infinity && component == low {
                    // A unique minimum has unit distance even when chroma overflows.
                    let minima = [r, g, b].filter { $0 == low }.count
                    if minima == 1 { return 1 }
                }
                return (high - component) / delta
            }
            let redDistance = distance(r)
            let greenDistance = distance(g)
            let blueDistance = distance(b)
            if high == r { h = blueDistance - greenDistance }
            else if high == g { h = 2 + (redDistance - blueDistance) }
            else { h = 4 + (greenDistance - redDistance) }
            if h < 0 { h += 6 }
            h /= 6
        }
        if h.isNaN { h = .nan }
        if s.isNaN { s = .nan }
        hue?.pointee = h
        saturation?.pointee = s
        brightness?.pointee = high
        alpha?.pointee = componentAlpha
        return true
    }

    // docs/spec/UIKit/UIGraphicsImageRenderer.md, D18, U44 and U49: these change
    // the current context, and without one there is nothing to change.
    public func setFill() { UIGraphicsGetCurrentContext()?.setFillColor(cgColor) }
    public func setStroke() { UIGraphicsGetCurrentContext()?.setStrokeColor(cgColor) }
    public func set() {
        setFill()
        setStroke()
    }

    open func withAlphaComponent(_ alpha: CGFloat) -> UIColor {
        if dynamicProvider != nil { nashiUnimplemented("UIColor.withAlphaComponent for dynamic colors") }
        let color = cgColor
        if native {
            let value = Self.clampedAlpha(alpha)
            if value == componentAlpha { return self }
            return UIColor(cgColor: color.copy(alpha: value)!)
        }
        return UIColor(cgColor: color.copy(alpha: alpha)!)
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        return self
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIColor else { return false }
        if self === other { return true }
        if dynamicProvider != nil || other.dynamicProvider != nil {
            return false
        }
        guard let quartz, let theirs = other.quartz else { return false }
        if !native && !other.native { return quartz == theirs }
        return componentAlpha == other.componentAlpha && quartz.colorSpace == theirs.colorSpace &&
            quartz.components == theirs.components
    }

    open override var hash: Int {
        if dynamicProvider != nil { return ObjectIdentifier(self).hashValue }
        guard let quartz else { return super.hash }
        var hasher = Hasher()
        if native {
            hasher.combine(quartz.colorSpace)
            hasher.combine(quartz.components)
            hasher.combine(componentAlpha)
        } else {
            hasher.combine(quartz)
        }
        return hasher.finalize()
    }

    open override var description: String {
        if dynamicProvider != nil { nashiUnimplemented("UIColor.description for dynamic colors") }
        guard let quartz, let space = quartz.colorSpace, let values = quartz.components else { return super.description }
        if space.model == .lab { nashiUnimplemented("UIColor.description") }
        let label: String
        switch space.name {
        case CGColorSpace.extendedSRGB: label = "UIExtendedSRGBColorSpace"
        case CGColorSpace.extendedGray: label = "UIExtendedGrayColorSpace"
        default: label = space.model == .rgb ? "kCGColorSpaceModelRGB" : "kCGColorSpaceModelMonochrome"
        }
        let colorComponents = Array(values.dropLast()) + [componentAlpha]
        let components = ([label] + colorComponents.map { $0.isNaN ? "nan" : String(format: "%g", Double($0)) }).joined(separator: " ")
        if space.name == "kCGColorSpaceExtendedLinearSRGB" {
            return components + " contentHeadroom=undefined"
        }
        return components
    }

    open override var debugDescription: String {
        if dynamicProvider != nil { nashiUnimplemented("UIColor.debugDescription for dynamic colors") }
        return description
    }

    private static let fixedclear = UIColor(white: 0, alpha: 0)
    open class var clear: UIColor { fixedclear }
    private static let fixedblack = UIColor(white: 0, alpha: 1)
    open class var black: UIColor { fixedblack }
    private static let fixedblue = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
    open class var blue: UIColor { fixedblue }
    private static let fixedbrown = UIColor(red: 0.6, green: 0.4, blue: 0.2, alpha: 1)
    open class var brown: UIColor { fixedbrown }
    private static let fixedcyan = UIColor(red: 0, green: 1, blue: 1, alpha: 1)
    open class var cyan: UIColor { fixedcyan }
    private static let fixeddarkGray = UIColor(white: 1 / 3, alpha: 1)
    open class var darkGray: UIColor { fixeddarkGray }
    private static let fixedgray = UIColor(white: 0.5, alpha: 1)
    open class var gray: UIColor { fixedgray }
    private static let fixedgreen = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
    open class var green: UIColor { fixedgreen }
    private static let fixedlightGray = UIColor(white: 2 / 3, alpha: 1)
    open class var lightGray: UIColor { fixedlightGray }
    private static let fixedmagenta = UIColor(red: 1, green: 0, blue: 1, alpha: 1)
    open class var magenta: UIColor { fixedmagenta }
    private static let fixedorange = UIColor(red: 1, green: 0.5, blue: 0, alpha: 1)
    open class var orange: UIColor { fixedorange }
    private static let fixedpurple = UIColor(red: 0.5, green: 0, blue: 0.5, alpha: 1)
    open class var purple: UIColor { fixedpurple }
    private static let fixedred = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    open class var red: UIColor { fixedred }
    private static let fixedwhite = UIColor(white: 1, alpha: 1)
    open class var white: UIColor { fixedwhite }
    private static let fixedyellow = UIColor(red: 1, green: 1, blue: 0, alpha: 1)
    open class var yellow: UIColor { fixedyellow }
    private static let fixeddarkText = UIColor(white: 0, alpha: 1)
    open class var darkText: UIColor { fixeddarkText }
    private static let fixedlightText = UIColor(white: 1, alpha: 0.6)
    open class var lightText: UIColor { fixedlightText }
}
