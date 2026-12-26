// SPDX-License-Identifier: Apache-2.0

// Shadows and color matrices on a composed layer, for SwiftUI's effects
// (docs/spec/SwiftUI/ViewEffects.md, "Drawing").
import Foundation
import CoreGraphics
internal import NashiRuntime

internal enum NashiLayerEffect {
    /// Three rows of red, green, blue and a constant, on encoded unpremultiplied components.
    case colorMatrix([CGFloat])
    case shadow(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat, radius: CGFloat, offset: CGSize)
}

@_silgen_name("_NashiSetLayerClip")
@usableFromInline
internal func nashiSetLayerClip(_ layer: CALayer, _ path: CGPath, _ evenOdd: Bool, _ antialiased: Bool) {
    layer.nashiClipPath = path
    layer.nashiClipEvenOdd = evenOdd
    layer.nashiClipAntialiased = antialiased
}

@_silgen_name("_NashiAddLayerShadow")
@usableFromInline
internal func nashiAddLayerShadow(_ layer: CALayer, _ color: CGColor, _ radius: CGFloat, _ offset: CGSize) {
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let converted = color.converted(to: space, intent: .defaultIntent, options: nil),
          let c = converted.components, c.count == 4 else { nashiUnimplemented("View.shadow(color:radius:x:y:)") }
    layer.nashiEffects.append(.shadow(red: c[0], green: c[1], blue: c[2], alpha: c[3], radius: radius, offset: offset))
}

/// Adjacent matrices are one matrix: nothing is clamped between them.
@_silgen_name("_NashiAddLayerColorMatrix")
@usableFromInline
internal func nashiAddLayerColorMatrix(_ layer: CALayer, _ outer: [CGFloat]) {
    guard case .colorMatrix(let inner)? = layer.nashiEffects.last else {
        layer.nashiEffects.append(.colorMatrix(outer))
        return
    }
    var product = [CGFloat](repeating: 0, count: 12)
    for row in 0..<3 {
        for column in 0..<4 {
            var sum: CGFloat = column == 3 ? outer[row * 4 + 3] : 0
            for k in 0..<3 { sum += outer[row * 4 + k] * inner[k * 4 + column] }
            product[row * 4 + column] = sum
        }
    }
    layer.nashiEffects[layer.nashiEffects.count - 1] = .colorMatrix(product)
}

extension CALayer {
    /// Composes the layer in a transparency layer, without its last effect, and applies that effect.
    func renderEffects(in ctx: CGContext, _ render: (CGContext) -> Void) {
        let effect = nashiEffects.removeLast()
        defer { nashiEffects.append(effect) }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        // The layer's own opacity fades it and its shadow together.
        let fadesAfter: Bool
        if case .shadow = effect { fadesAfter = opacity < 1 && !nashiUnfaded } else { fadesAfter = false }
        if fadesAfter {
            ctx.setAlpha(CGFloat(opacity))
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
            nashiUnfaded = true
        }
        defer {
            if fadesAfter {
                ctx.endTransparencyLayer()
                nashiUnfaded = false
            }
        }
        let transform = ctx.nashiDeviceTransform
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        render(ctx)
        ctx.nashiFilterTransparencyLayer { pixels, width, height in
            switch effect {
            case .colorMatrix(let matrix):
                nashiApply(matrix, to: pixels, count: width * height)
            case let .shadow(red, green, blue, alpha, radius, offset):
                let scale = (transform.a * transform.a + transform.b * transform.b).squareRoot()
                nashiCastShadow(in: pixels, width: width, height: height, color: [red, green, blue], alpha: alpha,
                                sigma: radius * scale,
                                dx: Int((offset.width * transform.a + offset.height * transform.c).rounded()),
                                // The buffer's rows run against the device's y.
                                dy: -Int((offset.width * transform.b + offset.height * transform.d).rounded()))
            }
        }
        ctx.endTransparencyLayer()
    }
}

private func nashiApply(_ matrix: [CGFloat], to pixels: UnsafeMutablePointer<UInt8>, count: Int) {
    let m = matrix.map { Float($0) }
    for index in 0..<count {
        let pixel = pixels + index * 4
        let alpha = Float(pixel[3])
        guard alpha > 0 else { continue }
        let r = Float(pixel[0]) / alpha, g = Float(pixel[1]) / alpha, b = Float(pixel[2]) / alpha
        for row in 0..<3 {
            let value = m[row * 4] * r + m[row * 4 + 1] * g + m[row * 4 + 2] * b + m[row * 4 + 3]
            // A color may pass 1, and so its alpha here: compositing clamps what results.
            pixel[row] = UInt8(min(255, max(0, value) * alpha + 0.5))
        }
    }
}

/// Puts under the premultiplied pixels their alpha in the shadow's color, moved and blurred by a
/// Gaussian whose standard deviation is the radius.
private func nashiCastShadow(in pixels: UnsafeMutablePointer<UInt8>, width: Int, height: Int,
                             color: [CGFloat], alpha: CGFloat, sigma: CGFloat, dx: Int, dy: Int) {
    guard sigma <= 512, abs(dx) <= 1 << 20, abs(dy) <= 1 << 20 else {
        nashiUnimplemented("View.shadow(color:radius:x:y:)")
    }
    var minX = width, minY = height, maxX = -1, maxY = -1
    for y in 0..<height {
        let row = UnsafeRawPointer(pixels + y * width * 4)
        var x = 0
        while x < width {
            // Two clear pixels at once: most of the layer is.
            if x + 2 <= width && row.loadUnaligned(fromByteOffset: x * 4, as: UInt64.self) & 0xFF00_0000_FF00_0000 == 0 {
                x += 2
                continue
            }
            if pixels[(y * width + x) * 4 + 3] != 0 {
                (minX, maxX) = (min(minX, x), max(maxX, x))
                (minY, maxY) = (min(minY, y), max(maxY, y))
            }
            x += 1
        }
    }
    guard maxX >= 0 else { return }
    let reach = Int((3 * sigma).rounded(.up))
    let left = max(0, minX + dx - reach), right = min(width - 1, maxX + dx + reach)
    let top = max(0, minY + dy - reach), bottom = min(height - 1, maxY + dy + reach)
    guard left <= right, top <= bottom else { return }
    var alphas = [UInt8]()
    alphas.reserveCapacity((maxX - minX + 1) * (maxY - minY + 1))
    for y in minY...maxY {
        for x in minX...maxX { alphas.append(pixels[(y * width + x) * 4 + 3]) }
    }
    let key = NashiShadowKey(alphas: alphas, width: maxX - minX + 1, sigma: sigma, dx: dx, dy: dy,
                             left: left - minX, right: right - minX, top: top - minY, bottom: bottom - minY)
    let columns = right - left + 1
    let shadow = NashiShadowKey.kept(key) {
        nashiShadowPlane(key)
    }
    let premultiplied = color.map { Float($0 * alpha) } + [Float(alpha)]
    for y in top...bottom {
        for x in left...right {
            let pixel = pixels + (y * width + x) * 4
            let under = shadow[(y - top) * columns + x - left] * (1 - Float(pixel[3]) / 255)
            if under <= 0 { continue }
            for channel in 0..<4 {
                pixel[channel] = UInt8(min(255, Float(pixel[channel]) + under * premultiplied[channel] + 0.5))
            }
        }
    }
}

/// All that the blurred alpha of a shadow follows from: the alpha that casts it, the blur, the
/// offset, and where the shadow's rectangle lies from the box of that alpha.
private struct NashiShadowKey: Equatable {
    var alphas: [UInt8]
    var width: Int
    var sigma: CGFloat
    var dx, dy, left, right, top, bottom: Int

    /// The planes of the last few shadows, so that one that stays the same from picture to picture
    /// is blurred once.
    nonisolated(unsafe) private static var planes: [(key: NashiShadowKey, plane: [Float])] = []
    private static let lock = NSLock()
    private static let entries = 8
    // A bound on the memory kept, not an observed limit.
    private static let largest = 1 << 21

    static func kept(_ key: NashiShadowKey, _ make: () -> [Float]) -> [Float] {
        lock.lock()
        defer { lock.unlock() }
        if let index = planes.firstIndex(where: { $0.key == key }) {
            let found = planes.remove(at: index)
            planes.append(found)
            return found.plane
        }
        let plane = make()
        if plane.count <= largest {
            planes.append((key, plane))
            if planes.count > entries { planes.removeFirst() }
        }
        return plane
    }
}

/// The alpha of `key` moved and blurred, over the shadow's rectangle.
private func nashiShadowPlane(_ key: NashiShadowKey) -> [Float] {
    let (sigma, dx, dy, left, right, top, bottom) = (key.sigma, key.dx, key.dy, key.left, key.right, key.top, key.bottom)
    let (minX, maxX, minY, maxY) = (0, key.width - 1, 0, key.alphas.count / key.width - 1)
    let reach = Int((3 * sigma).rounded(.up))
    var kernel: [Float] = (-reach...reach).map { reach == 0 ? 1 : Float(exp(-0.5 * pow(CGFloat($0) / sigma, 2))) }
    let total = kernel.reduce(0, +)
    kernel = kernel.map { $0 / total }
    let columns = right - left + 1
    var shadow = [Float](repeating: 0, count: columns * (bottom - top + 1))
    // The source rows that reach the shadow, blurred across.
    let firstRow = max(minY, top - dy - reach), lastRow = min(maxY, bottom - dy + reach)
    guard firstRow <= lastRow else { return shadow }
    var across = [Float](repeating: 0, count: columns * (lastRow - firstRow + 1))
    for y in firstRow...lastRow {
        for x in minX...maxX {
            let value = Float(key.alphas[y * key.width + x])
            if value == 0 { continue }
            let first = max(left, x + dx - reach), last = min(right, x + dx + reach)
            if first > last { continue }
            for target in first...last {
                across[(y - firstRow) * columns + target - left] += value * kernel[target - x - dx + reach]
            }
        }
    }
    for y in top...bottom {
        for offset in -reach...reach {
            let source = y - dy - offset
            guard source >= firstRow, source <= lastRow else { continue }
            let weight = kernel[offset + reach]
            for x in 0..<columns { shadow[(y - top) * columns + x] += weight * across[(source - firstRow) * columns + x] }
        }
    }
    return shadow
}
