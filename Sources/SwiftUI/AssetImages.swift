// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/AssetImages.md.

import Foundation
import UIKit
import CoreGraphics
internal import NashiRuntime

/// A picture painted when it is first asked for, and kept.
@MainActor internal final class PaintedOnce {
    private var paint: (@MainActor () -> UIImage)?
    private var painted: UIImage?

    init(_ paint: @escaping @MainActor () -> UIImage) { self.paint = paint }

    func picture() -> UIImage {
        if let painted { return painted }
        let picture = paint!()
        (painted, paint) = (picture, nil)
        return picture
    }
}

/// The last bitmap a view's image was sampled into, and what it was sampled from.
internal struct ImageRaster {
    let base: UIImage
    let scheme: ColorScheme
    let color: UIColor?
    let width: Int
    let height: Int
    let interpolation: Image.Interpolation?
    let drawn: PaintedOnce
}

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
        (content, symbol) = (ImageContent(source: .named(name, bundle)), nil)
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

extension Image {
    /// The name of a system symbol a tab item draws; nil for any other image, and for a symbol with a
    /// mode or a variable value of its own, which `tabPicture` refuses.
    var tabSymbol: String? {
        guard let symbol, symbol.variableValue == nil, content.renderingMode == nil, content.interpolation == nil else {
            return nil
        }
        return symbol.name
    }

    /// The bitmap a tab item takes as it is; a name or a mode of the image's own is not drawn there.
    var tabPicture: UIImage {
        guard symbol == nil, case let .uiImage(picture) = content.source, content.renderingMode == nil, content.interpolation == nil else {
            nashiUnimplemented("View.tabItem(_:)")
        }
        return picture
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

    /// `base` is the resolved image, the same object from one layout to the next; `image` is what is drawn of it.
    @MainActor func draw(_ image: UIImage, of base: UIImage, in rect: CGRect, engine: ViewEngine, node: ViewNode,
                         environment: EnvironmentValues) {
        guard !HiddenLayout.active else { return }
        // Every way of drawing takes the variant of the content's scheme, not the device's.
        let scheme = environment.colorScheme
        let image = image.nashiVariant(dark: scheme == .dark)
        var shown = image
        var templateColor: UIColor?
        let template = content.renderingMode.map { $0 == .template } ?? (image.renderingMode == .alwaysTemplate)
        // Only a template by mode or modifier takes the style here; a symbol that is one otherwise would be
        // sampled in the bitmap's default fill.
        guard template || !(image.isSymbolImage && image.nashiIsTemplate) else {
            nashiUnimplemented("Image(uiImage:) template rendering")
        }
        if template {
            // A gradient has no one color to tint with.
            guard let color = environment.barTemplateColor ?? foregroundPaint(environment).color else { nashiUnimplemented("View.foregroundStyle(_:)") }
            templateColor = Self.halfPrecision(color)
            shown = image.withTintColor(templateColor!, renderingMode: .alwaysOriginal)
        } else if image.renderingMode == .alwaysTemplate {
            shown = image.withRenderingMode(.alwaysOriginal)
        }
        // A dynamic tint of the image would otherwise resolve wherever its layer happens to be drawn.
        if let tint = shown.nashiTint {
            let traits = UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light)
            shown = shown.withTintColor(tint.resolvedColor(with: traits), renderingMode: shown.renderingMode)
        }
        // A name that found nothing draws nothing.
        guard shown.cgImage != nil else { return }
        // Cap insets and tiling keep the image view's drawing.
        guard caps.map({ $0 == EdgeInsets() }) ?? true, mode == .stretch else {
            guard content.interpolation != Image.Interpolation.none else {
                nashiUnimplemented("Image.interpolation(_:) with cap insets or tiling")
            }
            return engine.drawImage(shown, in: rect, scheme: scheme)
        }
        resample(shown, of: base, color: templateColor, in: rect, engine: engine, node: node, scheme: scheme)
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
    // or the nearest one at `.none`; `.low` and `.medium` draw as no level does, and `.high` differs only where
    // it reduces (memo A16, A17).
    @MainActor private func resample(_ image: UIImage, of base: UIImage, color: UIColor?, in rect: CGRect,
                                     engine: ViewEngine, node: ViewNode, scheme: ColorScheme) {
        let scale = UIScreen.main.scale
        let left = (rect.minX * scale).rounded(), top = (rect.minY * scale).rounded()
        let width = (rect.maxX * scale).rounded() - left, height = (rect.maxY * scale).rounded() - top
        let sourceWidth = (image.size.width * image.scale).rounded(), sourceHeight = (image.size.height * image.scale).rounded()
        if width == sourceWidth && height == sourceHeight { return engine.drawImage(image, in: rect, scheme: scheme) }
        guard left.isFinite, top.isFinite, width >= 1, height >= 1 else { return }
        let level = content.interpolation
        let nearest = level == Image.Interpolation.none
        // The whole image is drawn, wherever the window is now, so a later move shows the rest of it.
        // Beyond this many pixels (256 MB) the image view filters instead (the known gaps).
        guard width * height <= 67_108_864 else {
            guard !nearest else { nashiUnimplemented("Image.interpolation(_:) raster extent") }
            return engine.drawImage(image, in: rect, scheme: scheme)
        }
        let raster: ImageRaster
        if let last = node.imageRaster, last.base === base, last.scheme == scheme, last.color == color, last.width == Int(width),
           last.height == Int(height), last.interpolation == level {
            raster = last
        } else {
            guard sourceWidth >= 1, sourceHeight >= 1, sourceWidth <= 16_384, sourceHeight <= 16_384 else {
                nashiUnimplemented("Image drawing raster extent")
            }
            let from = (width: Int(sourceWidth), height: Int(sourceHeight)), to = (width: Int(width), height: Int(height))
            let drawn = PaintedOnce {
                let cost = NashiCostParts.begin(.imageScale)
                defer { NashiCostParts.end(cost) }
                let bitmap = level == .high && (to.width < from.width || to.height < from.height)
                    ? Self.reducedSmoothly(image, scheme: scheme, from: from, to: to)
                    : Self.sampled(image, scheme: scheme, from: from, to: to, nearest: nearest)
                return UIImage(cgImage: bitmap, scale: scale, orientation: .up)
            }
            raster = ImageRaster(base: base, scheme: scheme, color: color, width: to.width, height: to.height,
                                 interpolation: level, drawn: drawn)
            node.imageRaster = raster
        }
        engine.drawPicture(in: CGRect(x: left / scale, y: top / scale, width: width / scale, height: height / scale),
                           exposesImageView: engine.exposesNavigationMenuImage) {
            raster.drawn.picture()
        }
    }

    // The image in its own pixels, and an empty bitmap of the size it is sampled into.
    @MainActor private static func bitmaps(_ image: UIImage, scheme: ColorScheme, from: (width: Int, height: Int),
                                           to: (width: Int, height: Int)) -> (source: CGContext, output: CGContext) {
        guard let source = bitmap(width: from.width, height: from.height),
              let output = bitmap(width: to.width, height: to.height),
              source.data != nil, output.data != nil else {
            nashiUnimplemented("Image drawing raster extent")
        }
        source.translateBy(x: 0, y: CGFloat(from.height))
        source.scaleBy(x: 1, y: -1)
        UIGraphicsPushContext(source)
        // `draw(in:)` takes the variant of the current traits, which here are still the hosting view's.
        UITraitCollection(userInterfaceStyle: scheme == .dark ? .dark : .light).performAsCurrent {
            image.draw(in: CGRect(x: 0, y: 0, width: from.width, height: from.height))
        }
        UIGraphicsPopContext()
        return (source, output)
    }

    // `.high` where it reduces: the mean of four bilinear samples on a turned grid around the pixel's center.
    // Each axis spreads them as the root of `(f - 1) / 3` for a reduction `f`, up to one source pixel from 4 on,
    // and an enlarged axis not at all (`interpolation_high_reductions`; the pairing, `interpolation_downscale`).
    @MainActor private static func reducedSmoothly(_ image: UIImage, scheme: ColorScheme, from: (width: Int, height: Int),
                                                   to: (width: Int, height: Int)) -> CGImage {
        let (source, output) = bitmaps(image, scheme: scheme, from: from, to: to)
        let input = source.data!.assumingMemoryBound(to: UInt8.self)
        let pixels = output.data!.assumingMemoryBound(to: UInt8.self)
        let across = Double(from.width) / Double(to.width), down = Double(from.height) / Double(to.height)
        let spreadX = min(1, max(0, (across - 1) / 3)).squareRoot(), spreadY = min(1, max(0, (down - 1) / 3)).squareRoot()
        let grid = [(-1.5, 0.5), (-0.5, -1.5), (0.5, 1.5), (1.5, -0.5)]
        func taps(at center: Double, offset: Double, count: Int, stride: Int) -> (Int, Int, Double) {
            let position = min(Double(count - 1), max(0, center + offset))
            let first = Int(position)
            return (first * stride, min(count - 1, first + 1) * stride, position - Double(first))
        }
        let columns = (0..<to.width).flatMap { column in
            grid.map { dx, _ in
                taps(at: (Double(column) + 0.5) * across - 0.5, offset: dx * spreadX, count: from.width, stride: 4)
            }
        }
        func value(at address: UnsafePointer<UInt8>) -> SIMD4<Double> {
            SIMD4(Double(address[0]), Double(address[1]), Double(address[2]), Double(address[3]))
        }
        for row in 0..<to.height {
            let rows = grid.map { _, dy in
                taps(at: (Double(row) + 0.5) * down - 0.5, offset: dy * spreadY,
                     count: from.height, stride: source.bytesPerRow)
            }
            var pixel = pixels + row * output.bytesPerRow
            for column in 0..<to.width {
                var sum = SIMD4<Double>.zero
                for index in rows.indices {
                    let (left, next, right) = columns[column * grid.count + index]
                    let (top, bottom, under) = rows[index]
                    let above = value(at: input + top + left) * (1 - right) + value(at: input + top + next) * right
                    let below = value(at: input + bottom + left) * (1 - right) + value(at: input + bottom + next) * right
                    sum += above * (1 - under) + below * under
                }
                for channel in 0..<4 { pixel[channel] = UInt8(clamping: Int((sum[channel] / 4).rounded())) }
                pixel += 4
            }
        }
        guard let drawn = output.makeImage() else { nashiUnimplemented("Image drawing bitmap") }
        return drawn
    }

    @MainActor private static func sampled(_ image: UIImage, scheme: ColorScheme, from: (width: Int, height: Int),
                                           to: (width: Int, height: Int), nearest: Bool) -> CGImage {
        let (source, output) = bitmaps(image, scheme: scheme, from: from, to: to)
        let input = source.data!.assumingMemoryBound(to: UInt8.self)
        let pixels = output.data!.assumingMemoryBound(to: UInt8.self)

        // The two source pixels a destination pixel reads on one axis, and the weight of the second
        // in parts of twice the destination's length.
        func taps(_ position: Int, _ count: Int, _ length: Int, upward: Bool) -> (Int, Int, Int) {
            let center = (2 * position + 1) * count
            if nearest {
                // A center on a boundary takes the pixel toward the right and the top (`interpolation_downscale`).
                let index = (upward ? center - 1 : center) / (2 * length)
                return (index, index, 0)
            }
            let shifted = center - length + 2 * length
            let index = shifted / (2 * length) - 1
            return (max(0, index), min(count - 1, index + 1), shifted % (2 * length))
        }
        let columns = (0..<to.width).map { taps($0, from.width, to.width, upward: false) }
        let across = 2 * to.width, down = 2 * to.height
        for row in 0..<to.height {
            let (upper, lower, under) = taps(row, from.height, to.height, upward: true)
            let above = input + upper * source.bytesPerRow, below = input + lower * source.bytesPerRow
            var pixel = pixels + row * output.bytesPerRow
            for (near, far, right) in columns {
                for channel in 0..<4 {
                    let first = Int(above[near * 4 + channel]) * (across - right) + Int(above[far * 4 + channel]) * right
                    let second = Int(below[near * 4 + channel]) * (across - right) + Int(below[far * 4 + channel]) * right
                    pixel[channel] = UInt8((first * (down - under) + second * under + across * down / 2) / (across * down))
                }
                pixel += 4
            }
        }
        guard let drawn = output.makeImage() else { nashiUnimplemented("Image drawing bitmap") }
        return drawn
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
