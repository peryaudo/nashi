// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/AssetImages.md.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

/// What an `Image` shows and the modifiers that stay with it.
@usableFromInline internal struct ImageContent: Equatable, Sendable {
    enum Source: Sendable {
        case uiImage(UIImage)
        case named(String, Bundle?)
    }
    let source: Source
    // Unset until `renderingMode(_:)` is called: a call with `nil` is a setting of its own (memo A14).
    var renderingMode: Image.TemplateRenderingMode??
    var interpolation: Image.Interpolation?

    @usableFromInline static func == (lhs: Self, rhs: Self) -> Bool {
        let same = switch (lhs.source, rhs.source) {
        case let (.uiImage(a), .uiImage(b)): a === b
        case let (.named(a, first), .named(b, second)): a == b && first == second
        default: false
        }
        return same && lhs.renderingMode == rhs.renderingMode && lhs.interpolation == rhs.interpolation
    }
}

extension Image {
    public enum TemplateRenderingMode: Equatable, Hashable, Sendable {
        case template
        case original
    }

    public enum Interpolation: Equatable, Hashable, Sendable {
        case none
        case low
        case medium
        case high
    }

    public init(_ name: String, bundle: Bundle? = nil) {
        content = ImageContent(source: .named(name, bundle))
    }

    public func renderingMode(_ renderingMode: Image.TemplateRenderingMode?) -> Image {
        var copy = self
        copy.content.renderingMode = .some(renderingMode)
        return copy
    }

    public func interpolation(_ interpolation: Image.Interpolation) -> Image {
        var copy = self
        copy.content.interpolation = interpolation
        return copy
    }
}

// Name lookup and drawing, for `Image`'s layout.
extension Image {
    /// An image set of the bundle under the environment's appearance, and nothing for another name: the
    /// loose files UIKit also finds are not looked at (memo A1, A3, A5).
    @MainActor func resolvedImage(in environment: EnvironmentValues) -> UIImage {
        switch content.source {
        case let .uiImage(image):
            return image
        case let .named(name, bundle):
            guard let record = (bundle ?? .main).resourceURL?.appendingPathComponent("NashiImages")
                    .appendingPathComponent(name + ".plist"),
                  FileManager.default.fileExists(atPath: record.path) else { return UIImage() }
            let traits = UITraitCollection(userInterfaceStyle: environment.colorScheme == .dark ? .dark : .light)
            return UIImage(named: name, in: bundle, compatibleWith: traits) ?? UIImage()
        }
    }

    @MainActor func draw(_ image: UIImage, in rect: CGRect, engine: ViewEngine, environment: EnvironmentValues) {
        guard !HiddenLayout.active else { return }
        var shown = image
        let template = content.renderingMode.map { $0 == .template } ?? (image.renderingMode == .alwaysTemplate)
        if template {
            guard let color = foregroundPaint(environment).color else { nashiUnimplemented("View.tint(_:)") }
            shown = image.withTintColor(Self.halfPrecision(color), renderingMode: .alwaysOriginal)
        } else if image.renderingMode == .alwaysTemplate {
            shown = image.withRenderingMode(.alwaysOriginal)
        }
        // A name that found nothing draws nothing.
        guard shown.cgImage != nil else { return }
        // Cap insets and tiling keep the image view's drawing.
        guard caps.map({ $0 == EdgeInsets() }) ?? true, mode == .stretch else {
            guard content.interpolation != Image.Interpolation.none else {
                nashiUnimplemented("Image.interpolation(_:) with cap insets or tiling")
            }
            return engine.drawImage(shown, in: rect)
        }
        resample(shown, in: rect, engine: engine)
    }

    // A template's color goes through half floats, as a fill's does: 0.1 reads 25 of 255 and 0.7 reads 179
    // (`Tests/AssetImagesApp`).
    private static func halfPrecision(_ color: UIColor) -> UIColor {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard color.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            nashiUnimplemented("Image.renderingMode(_:) template color")
        }
        func half(_ value: CGFloat) -> CGFloat { CGFloat(Float16(value)) }
        return UIColor(red: half(red), green: half(green), blue: half(blue), alpha: half(alpha))
    }

    // An image that does not lie pixel on pixel is sampled here: bilinear between source pixel centers,
    // or the nearest one at `.none`; `.low` and `.medium` draw as no level does (memo A16, A17).
    @MainActor private func resample(_ image: UIImage, in rect: CGRect, engine: ViewEngine) {
        let scale = UIScreen.main.scale
        let left = (rect.minX * scale).rounded(), top = (rect.minY * scale).rounded()
        let right = (rect.maxX * scale).rounded(), bottom = (rect.maxY * scale).rounded()
        let sourceWidth = (image.size.width * image.scale).rounded(), sourceHeight = (image.size.height * image.scale).rounded()
        if right - left == sourceWidth && bottom - top == sourceHeight { return engine.drawImage(image, in: rect) }
        // How `.high` reduces is not established (the known gaps).
        if content.interpolation == .high && (right - left < sourceWidth || bottom - top < sourceHeight) {
            nashiUnimplemented("Image.interpolation(_:) .high reducing")
        }
        // Only what the window shows is computed.
        let window = engine.host?.window?.bounds ?? rect
        let first = (x: max(left, (window.minX * scale).rounded(.down)), y: max(top, (window.minY * scale).rounded(.down)))
        let end = (x: min(right, (window.maxX * scale).rounded(.up)), y: min(bottom, (window.maxY * scale).rounded(.up)))
        guard first.x < end.x, first.y < end.y else { return }
        guard sourceWidth >= 1, sourceHeight >= 1, sourceWidth <= 16_384, sourceHeight <= 16_384,
              right - left <= 1_000_000, bottom - top <= 1_000_000,
              let source = Self.bitmap(width: Int(sourceWidth), height: Int(sourceHeight)),
              let output = Self.bitmap(width: Int(end.x - first.x), height: Int(end.y - first.y)),
              let from = source.data?.assumingMemoryBound(to: UInt8.self),
              let to = output.data?.assumingMemoryBound(to: UInt8.self) else {
            nashiUnimplemented("Image drawing raster extent")
        }
        source.translateBy(x: 0, y: sourceHeight)
        source.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(source)
        image.draw(in: CGRect(x: 0, y: 0, width: sourceWidth, height: sourceHeight))
        UIGraphicsPopContext()

        let nearest = content.interpolation == Image.Interpolation.none
        // The two source pixels a destination pixel reads on one axis, and the weight of the second.
        func taps(_ position: Int, _ pixels: Int, _ length: Int, upward: Bool) -> (Int, Int, Double) {
            let center = (2 * position + 1) * pixels
            if nearest {
                // A center on a boundary takes the pixel toward the right and the top (`interpolation_downscale`).
                let index = (upward ? center - 1 : center) / (2 * length)
                return (index, index, 0)
            }
            let coordinate = Double(center) / Double(2 * length) - 0.5
            let index = Int(coordinate.rounded(.down))
            return (max(0, index), min(pixels - 1, index + 1), coordinate - Double(index))
        }
        let columns = (0..<output.width).map {
            taps($0 + Int(first.x - left), source.width, Int(right - left), upward: false)
        }
        for row in 0..<output.height {
            let (upper, lower, down) = taps(row + Int(first.y - top), source.height, Int(bottom - top), upward: true)
            for (column, (near, far, across)) in columns.enumerated() {
                for channel in 0..<4 {
                    func value(_ x: Int, _ y: Int) -> Double { Double(from[y * source.bytesPerRow + x * 4 + channel]) }
                    let above = value(near, upper) * (1 - across) + value(far, upper) * across
                    let below = value(near, lower) * (1 - across) + value(far, lower) * across
                    to[row * output.bytesPerRow + column * 4 + channel] = UInt8((above * (1 - down) + below * down).rounded())
                }
            }
        }
        guard let drawn = output.makeImage() else { nashiUnimplemented("Image drawing bitmap") }
        engine.drawImage(UIImage(cgImage: drawn, scale: scale, orientation: .up),
                         in: CGRect(x: first.x / scale, y: first.y / scale,
                                    width: (end.x - first.x) / scale, height: (end.y - first.y) / scale))
    }

    private static func bitmap(width: Int, height: Int) -> CGContext? {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }
}

public extension View {
    nonisolated func scaledToFit() -> some View {
        aspectRatio(contentMode: .fit)
    }

    nonisolated func scaledToFill() -> some View {
        aspectRatio(contentMode: .fill)
    }

    nonisolated func aspectRatio(_ aspectRatio: CGSize, contentMode: ContentMode) -> some View {
        self.aspectRatio(aspectRatio.width / aspectRatio.height, contentMode: contentMode)
    }
}
