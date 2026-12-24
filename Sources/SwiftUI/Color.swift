// SPDX-License-Identifier: Apache-2.0

// SwiftUI/Color: docs/spec/SwiftUI/Color.md.

import CoreGraphics
import Foundation
import UIKit
import Glibc
internal import NashiRuntime

@frozen public nonisolated struct Color: CustomStringConvertible, Equatable, Hashable, ShapeStyle, Sendable {
    @usableFromInline internal let storage: ColorStorage

    fileprivate init(_ storage: ColorStorage) { self.storage = storage }
    public init(_ color: UIColor) { self.init(.uiColor(color)) }
}

/// What a color was made from. Colors are equal when these are.
@usableFromInline internal indirect enum ColorStorage: Hashable, @unchecked Sendable {
    /// Components given in sRGB, linear or encoded.
    case components(Color.Resolved)
    case displayP3(red: Double, green: Double, blue: Double, opacity: Float)
    case uiColor(UIColor)
    case cgColor(CGColor)
    case named(String, Bundle?)
    case system(SystemColor)
    case faded(Color, Double)
    case mixed(Color, Color, Double, Gradient.ColorSpace)
}

@usableFromInline internal enum SystemColor: Hashable, Sendable {
    case blue, brown, cyan, gray, green, indigo, mint, orange, pink, purple, red, teal, yellow
    case primary, secondary, accent

    fileprivate var uiColor: UIColor {
        switch self {
        case .blue, .accent: .systemBlue
        case .brown: .systemBrown
        case .cyan: .systemCyan
        case .gray: .systemGray
        case .green: .systemGreen
        case .indigo: .systemIndigo
        case .mint: .systemMint
        case .orange: .systemOrange
        case .pink: .systemPink
        case .purple: .systemPurple
        case .red: .systemRed
        case .teal: .systemTeal
        case .yellow: .systemYellow
        case .primary: .label
        case .secondary: .secondaryLabel
        }
    }
}

// The sRGB transfer curve and the Display P3 matrix in the `Float` arithmetic that gives the
// recorded bits (memo, "Arithmetic"). Negative values mirror the curve, and 1 stays 1.
private func linearized(_ value: Float) -> Float {
    let magnitude = abs(value)
    let result = magnitude <= 0.04045 ? magnitude / 12.92 : powf(magnitude / 1.055 + Float(0.055 / 1.055), 2.4)
    return copysignf(result, value)
}

private func encodedSRGB(_ value: Float) -> Float {
    let magnitude = abs(value)
    if magnitude == 1 { return value }
    let result = magnitude <= 0.0031308 ? magnitude * 12.92 : 1.055 * powf(magnitude, 1 / 2.4) - 0.055
    return copysignf(result, value)
}

extension Color {
    public enum RGBColorSpace: Equatable, Hashable, Sendable {
        case sRGB
        case sRGBLinear
        case displayP3
    }

    @frozen public struct Resolved: Animatable, CustomStringConvertible, Codable, Hashable, ShapeStyle, Sendable {
        public var linearRed: Float
        public var linearGreen: Float
        public var linearBlue: Float
        public var opacity: Float

        public init(colorSpace: Color.RGBColorSpace = .sRGB, red: Float, green: Float, blue: Float, opacity: Float = 1) {
            switch colorSpace {
            case .sRGB:
                (linearRed, linearGreen, linearBlue) = (linearized(red), linearized(green), linearized(blue))
            case .sRGBLinear:
                (linearRed, linearGreen, linearBlue) = (red, green, blue)
            case .displayP3:
                let r = linearized(red), g = linearized(green), b = linearized(blue)
                linearRed = 1.2249 * r - 0.2247 * g
                linearGreen = -0.042 * r + 1.0419 * g
                linearBlue = -0.0197 * r - 0.0786 * g + 1.0979 * b
            }
            self.opacity = opacity
        }

        public var red: Float {
            get { encodedSRGB(linearRed) }
            set { linearRed = linearized(newValue) }
        }
        public var green: Float {
            get { encodedSRGB(linearGreen) }
            set { linearGreen = linearized(newValue) }
        }
        public var blue: Float {
            get { encodedSRGB(linearBlue) }
            set { linearBlue = linearized(newValue) }
        }

        public init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            let red = try container.decode(Float.self)
            let green = try container.decode(Float.self)
            let blue = try container.decode(Float.self)
            self.init(red: red, green: green, blue: blue, opacity: try container.decode(Float.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.unkeyedContainer()
            for value in [red, green, blue, opacity] { try container.encode(value) }
        }

        public var cgColor: CGColor {
            let components = [red, green, blue, opacity].map { CGFloat($0) }
            return components.withUnsafeBufferPointer {
                CGColor(colorSpace: CGColorSpace(name: CGColorSpace.extendedSRGB)!, components: $0.baseAddress!)!
            }
        }

        // `#RRGGBBAA`, each byte the component times 255 plus one half, truncated (memo, U20).
        public var description: String {
            "#" + [red, green, blue, opacity].map { component in
                let scaled = component * 255 + 0.5
                guard let byte = Int32(exactly: scaled.rounded(.towardZero)) else {
                    nashiUnimplemented("Color.Resolved.description")
                }
                return String(format: "%02X", UInt32(bitPattern: byte))
            }.joined()
        }
    }

    public init(_ name: String, bundle: Bundle? = nil) { self.init(.named(name, bundle)) }
    public init(_ resolved: Color.Resolved) { self.init(.components(resolved)) }

    public init(hue: Double, saturation: Double, brightness: Double, opacity: Double = 1) {
        precondition(hue.isFinite, "Color.init(hue:saturation:brightness:opacity:) requires a finite hue")
        // A hue of exactly 1 is 0; a sector other than the first five takes the last formula.
        let turn = hue == 1 ? 0 : hue * 6
        let sector = turn.rounded(.towardZero)
        let fraction = turn - sector
        let p = brightness * (1 - saturation)
        let q = brightness * (1 - saturation * fraction)
        let t = brightness * (1 - saturation * (1 - fraction))
        let rgb: (Double, Double, Double) = switch sector {
        case 0: (brightness, t, p)
        case 1: (q, brightness, p)
        case 2: (p, brightness, t)
        case 3: (p, q, brightness)
        case 4: (t, p, brightness)
        default: (brightness, p, q)
        }
        self.init(red: rgb.0, green: rgb.1, blue: rgb.2, opacity: opacity)
    }

    public init(_ colorSpace: Color.RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) {
        self.init(colorSpace, red: white, green: white, blue: white, opacity: opacity)
    }

    public init(_ colorSpace: Color.RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) {
        if colorSpace == .displayP3 {
            self.init(.displayP3(red: red, green: green, blue: blue, opacity: Float(opacity)))
        } else {
            self.init(.components(Resolved(colorSpace: colorSpace, red: Float(red), green: Float(green), blue: Float(blue),
                                           opacity: Float(opacity))))
        }
    }

    public init(uiColor: UIColor) { self.init(.uiColor(uiColor)) }
    public init(cgColor: CGColor) { self.init(.cgColor(cgColor)) }

    public var cgColor: CGColor? {
        switch storage {
        case .components(let value): value.cgColor
        case let .displayP3(red, green, blue, opacity):
            [red, green, blue, Double(opacity)].map { CGFloat($0) }.withUnsafeBufferPointer {
                CGColor(colorSpace: CGColorSpace(name: CGColorSpace.displayP3)!, components: $0.baseAddress!)
            }
        case .uiColor(let color): color.isDynamic ? nil : color.cgColor
        case .cgColor(let color): color
        case .named, .system: nil
        case let .faded(base, factor): base.cgColor.flatMap { $0.copy(alpha: $0.alpha * CGFloat(factor)) }
        case .mixed: nashiUnimplemented("Color.cgColor")
        }
    }

    public static var black: Color { Color(white: 0) }
    public static var white: Color { Color(white: 1) }
    public static var clear: Color { Color(white: 0, opacity: 0) }

    public static var blue: Color { Color(.system(.blue)) }
    public static var brown: Color { Color(.system(.brown)) }
    public static var cyan: Color { Color(.system(.cyan)) }
    public static var gray: Color { Color(.system(.gray)) }
    public static var green: Color { Color(.system(.green)) }
    public static var indigo: Color { Color(.system(.indigo)) }
    public static var mint: Color { Color(.system(.mint)) }
    public static var orange: Color { Color(.system(.orange)) }
    public static var pink: Color { Color(.system(.pink)) }
    public static var purple: Color { Color(.system(.purple)) }
    public static var red: Color { Color(.system(.red)) }
    public static var teal: Color { Color(.system(.teal)) }
    public static var yellow: Color { Color(.system(.yellow)) }

    public static var accentColor: Color { Color(.system(.accent)) }
    public static var primary: Color { Color(.system(.primary)) }
    public static var secondary: Color { Color(.system(.secondary)) }

    public func opacity(_ opacity: Double) -> Color { Color(.faded(self, opacity)) }
    public func mix(with rhs: Color, by fraction: Double, in colorSpace: Gradient.ColorSpace = .perceptual) -> Color {
        Color(.mixed(self, rhs, fraction, colorSpace))
    }
    public func exposureAdjust(_ stops: Double) -> Color { nashiUnimplemented("Color.exposureAdjust(_:)") }
    public func headroom(_ headroom: Double?) -> Color { nashiUnimplemented("Color.headroom(_:)") }

    public func resolve(in environment: EnvironmentValues) -> Color.Resolved {
        resolved(for: UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light))
    }

    public var description: String {
        switch storage {
        case .components(let value): value.description
        case let .displayP3(red, green, blue, opacity):
            "DisplayP3(red: \(red), green: \(green), blue: \(blue), opacity: \(opacity))"
        default: nashiUnimplemented("Color.description")
        }
    }

    /// The color a shape style paints with, for the styles that are colors.
    internal init?(style: some ShapeStyle) {
        if let color = style as? Color { self = color }
        else if let value = style as? Color.Resolved { self.init(value) }
        else { return nil }
    }

    /// The color as UIKit draws it; one that follows the environment stays dynamic.
    internal var uiColor: UIColor {
        switch storage {
        case .components, .displayP3: UIColor(cgColor: resolved(for: UITraitCollection()).cgColor)
        case .uiColor(let color): color
        case .cgColor(let color): UIColor(cgColor: color)
        case .system(let color): color.uiColor
        case .named, .faded, .mixed: UIColor { UIColor(cgColor: self.resolved(for: $0).cgColor) }
        }
    }

    private func resolved(for traits: UITraitCollection) -> Resolved {
        switch storage {
        case .components(let value): value
        case let .displayP3(red, green, blue, opacity):
            Resolved(colorSpace: .displayP3, red: Float(red), green: Float(green), blue: Float(blue), opacity: opacity)
        case .uiColor(let color): Self.resolved(color.resolvedColor(with: traits).cgColor)
        case .cgColor(let color): Self.resolved(color)
        case .system(let color): Self.resolved(color.uiColor.resolvedColor(with: traits).cgColor)
        case let .named(name, bundle):
            if let color = UIColor.nashiNamed(name, in: bundle ?? .main) {
                Self.resolved(color.resolvedColor(with: traits).cgColor)
            } else {
                Resolved(colorSpace: .sRGBLinear, red: 0, green: 0, blue: 0, opacity: 0)
            }
        case let .faded(base, factor): {
                var value = base.resolved(for: traits)
                value.opacity *= Float(factor)
                return value
            }()
        case let .mixed(first, second, fraction, space):
            space.mix(first.resolved(for: traits), second.resolved(for: traits), Float(fraction))
        }
    }

    private static func resolved(_ color: CGColor) -> Resolved {
        var color = color
        let name = color.colorSpace?.name
        let space: RGBColorSpace
        let gray: Bool
        switch name {
        case CGColorSpace.sRGB, CGColorSpace.extendedSRGB, "kCGColorSpaceDeviceRGB": (space, gray) = (.sRGB, false)
        case CGColorSpace.linearSRGB, CGColorSpace.extendedLinearSRGB: (space, gray) = (.sRGBLinear, false)
        case CGColorSpace.displayP3, CGColorSpace.extendedDisplayP3: (space, gray) = (.displayP3, false)
        case CGColorSpace.extendedGray, "kCGColorSpaceDeviceGray": (space, gray) = (.sRGB, true)
        default:
            guard let converted = color.converted(to: CGColorSpace(name: CGColorSpace.extendedSRGB)!,
                                                  intent: .defaultIntent, options: nil) else {
                nashiUnimplemented("Color.init(cgColor:)")
            }
            color = converted
            (space, gray) = (.sRGB, false)
        }
        let values = color.components!.map { Float($0) }
        return Resolved(colorSpace: space, red: values[0], green: values[gray ? 0 : 1], blue: values[gray ? 0 : 2],
                        opacity: Float(color.alpha))
    }
}

/// Only the color space that `Color.mix(with:by:in:)` names.
@frozen public struct Gradient {
    public struct ColorSpace: Hashable, Sendable {
        internal let isPerceptual: Bool

        public static var device: Gradient.ColorSpace { Gradient.ColorSpace(isPerceptual: false) }
        public static var perceptual: Gradient.ColorSpace { Gradient.ColorSpace(isPerceptual: true) }

        // Premultiplied interpolation, of encoded sRGB values or of Oklab coordinates.
        fileprivate func mix(_ first: Color.Resolved, _ second: Color.Resolved, _ fraction: Float) -> Color.Resolved {
            func coordinates(_ value: Color.Resolved) -> [Float] {
                isPerceptual ? oklab(value) : [value.red, value.green, value.blue]
            }
            let firstWeight = first.opacity * (1 - fraction), secondWeight = second.opacity * fraction
            let opacity = first.opacity * (1 - fraction) + second.opacity * fraction
            let mixed: [Float] = opacity == 0 ? [0, 0, 0] : zip(coordinates(first), coordinates(second)).map {
                ($0 * firstWeight + $1 * secondWeight) / opacity
            }
            guard isPerceptual else {
                return Color.Resolved(red: mixed[0], green: mixed[1], blue: mixed[2], opacity: opacity)
            }
            return fromOklab(mixed, opacity: opacity)
        }
    }
}

// Oklab, with the matrices its author publishes (https://bottosson.github.io/posts/oklab/).
private func oklab(_ value: Color.Resolved) -> [Float] {
    let r = value.linearRed, g = value.linearGreen, b = value.linearBlue
    let l = cbrtf(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    let m = cbrtf(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    let s = cbrtf(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return [0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s]
}

private func fromOklab(_ lab: [Float], opacity: Float) -> Color.Resolved {
    func cube(_ x: Float) -> Float { x * x * x }
    let l = cube(lab[0] + 0.3963377774 * lab[1] + 0.2158037573 * lab[2])
    let m = cube(lab[0] - 0.1055613458 * lab[1] - 0.0638541728 * lab[2])
    let s = cube(lab[0] - 0.0894841775 * lab[1] - 1.2914855480 * lab[2])
    return Color.Resolved(colorSpace: .sRGBLinear,
                          red: 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
                          green: -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
                          blue: -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s,
                          opacity: opacity)
}
