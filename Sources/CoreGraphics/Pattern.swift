// SPDX-License-Identifier: Apache-2.0

// Patterns and painting with one: docs/spec/CoreGraphics/Patterns.md.
internal import NashiRuntime
import Glibc

// iOS declares C function pointers, which Swift cannot spell for a parameter of
// a Swift class.
public typealias CGPatternDrawPatternCallback = (UnsafeMutableRawPointer?, CGContext) -> Void
public typealias CGPatternReleaseInfoCallback = (UnsafeMutableRawPointer?) -> Void

// A callback is kept as its code pointer alone, which is all that a C function
// pointer holds: a closure with captures does not compile on iOS.
private struct DrawCallback { let function: CGPatternDrawPatternCallback }
private struct ReleaseCallback { let function: CGPatternReleaseInfoCallback }

private func codePointer(_ words: (UInt, UInt), api: String) -> UInt {
    if words.1 != 0 { nashiUnimplemented(api) }
    return words.0
}

@frozen
public struct CGPatternCallbacks: BitwiseCopyable, @unchecked Sendable {
    public var version: UInt32
    private var drawCode: UInt = 0
    private var releaseCode: UInt = 0

    public var drawPattern: CGPatternDrawPatternCallback? {
        get { drawCode == 0 ? nil : unsafeBitCast((drawCode, UInt(0)), to: DrawCallback.self).function }
        set {
            // Not through `map`: a generic context would wrap the function.
            guard let newValue else { return drawCode = 0 }
            drawCode = codePointer(unsafeBitCast(DrawCallback(function: newValue), to: (UInt, UInt).self),
                             api: "CGPatternCallbacks.drawPattern")
        }
    }
    public var releaseInfo: CGPatternReleaseInfoCallback? {
        get { releaseCode == 0 ? nil : unsafeBitCast((releaseCode, UInt(0)), to: ReleaseCallback.self).function }
        set {
            // Not through `map`: a generic context would wrap the function.
            guard let newValue else { return releaseCode = 0 }
            releaseCode = codePointer(unsafeBitCast(ReleaseCallback(function: newValue), to: (UInt, UInt).self),
                             api: "CGPatternCallbacks.releaseInfo")
        }
    }

    public init() { version = 0 }
    public init(version: UInt32, drawPattern: CGPatternDrawPatternCallback?,
                releaseInfo: CGPatternReleaseInfoCallback?) {
        self.version = version
        self.drawPattern = drawPattern
        self.releaseInfo = releaseInfo
    }
}

// U1: other raw values are kept.
@frozen
public struct CGPatternTiling: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let noDistortion = Self(rawValue: 0)!
    public static let constantSpacingMinimalDistortion = Self(rawValue: 1)!
    public static let constantSpacing = Self(rawValue: 2)!
}

public final class CGPattern: Hashable {
    fileprivate let info: UnsafeMutableRawPointer?
    fileprivate let bounds: CGRect
    fileprivate let matrix: CGAffineTransform
    fileprivate let xStep: CGFloat
    fileprivate let yStep: CGFloat
    fileprivate let tiling: CGPatternTiling
    let isColored: Bool
    private let callbacks: CGPatternCallbacks

    public init?(info: UnsafeMutableRawPointer?, bounds: CGRect, matrix: CGAffineTransform,
                 xStep: CGFloat, yStep: CGFloat, tiling: CGPatternTiling, isColored: Bool,
                 callbacks: UnsafePointer<CGPatternCallbacks>) {
        self.info = info
        self.bounds = bounds
        self.matrix = matrix
        self.xStep = xStep
        self.yStep = yStep
        self.tiling = tiling
        self.isColored = isColored
        self.callbacks = callbacks.pointee
    }

    deinit { callbacks.releaseInfo?(info) }

    fileprivate var drawPattern: CGPatternDrawPatternCallback? { callbacks.drawPattern }

    public class var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGPattern.self)) }

    public static func == (lhs: CGPattern, rhs: CGPattern) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

extension CGContext {
    public func setFillColorSpace(_ space: CGColorSpace) {
        replaceFill(initialPaint(space, api: "CGContext.setFillColorSpace(_:)"))
    }
    public func setStrokeColorSpace(_ space: CGColorSpace) {
        replaceStroke(initialPaint(space, api: "CGContext.setStrokeColorSpace(_:)"))
    }
    // D16 and U42: without a pattern space current the call changes nothing.
    public func setFillPattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) {
        guard let space = state.fill.patternSpace else { return }
        replaceFill(patternPaint(space: space, pattern: pattern, components: components,
                                 api: "CGContext.setFillPattern(_:colorComponents:)"))
    }
    public func setStrokePattern(_ pattern: CGPattern, colorComponents components: UnsafePointer<CGFloat>) {
        guard let space = state.stroke.patternSpace else { return }
        replaceStroke(patternPaint(space: space, pattern: pattern, components: components,
                                   api: "CGContext.setStrokePattern(_:colorComponents:)"))
    }
    public func setPatternPhase(_ phase: CGSize) { state.patternPhase = phase }

    // The replaced paint may hold the last reference to a pattern, whose release
    // callback then runs after the state is written.
    func replaceFill(_ paint: Paint) {
        let old = state.fill
        state.fill = paint
        withExtendedLifetime(old) {}
    }
    func replaceStroke(_ paint: Paint) {
        let old = state.stroke
        state.stroke = paint
        withExtendedLifetime(old) {}
    }

    // U43 and U44.
    private func initialPaint(_ space: CGColorSpace, api: String) -> Paint {
        if space.model == .pattern { return Paint(patternSpace: space) }
        guard space.model == .rgb || space.model == .monochrome else { nashiUnimplemented(api) }
        return Paint()
    }

    // The color of a pattern in this context: the pattern's own alpha, and for
    // a stencil the color it is painted in.
    func patternPaint(space: CGColorSpace, pattern: CGPattern,
                      components: UnsafePointer<CGFloat>, api: String) -> Paint {
        guard let color = CGColor(patternSpace: space, pattern: pattern, components: components) else {
            nashiUnimplemented(api)
        }
        return patternPaint(color, api: api)
    }

    func patternPaint(_ color: CGColor, api: String) -> Paint {
        guard let pattern = color.pattern, let space = color.colorSpace, let values = color.components
        else { nashiUnimplemented(api) }
        var result = Paint()
        if !pattern.isColored {
            guard let base = space.baseColorSpace,
                  let solid = CGColor(colorSpace: base, components: values.dropLast() + [1])
            else { nashiUnimplemented(api) }
            result = paint(solid, api: api)
        }
        result.alpha = Self.clamp(color.alpha)
        result.patternSpace = space
        result.pattern = pattern
        return result
    }

    // Paints the pattern over `coverage` as one group (U29, U34, U35).
    func drawPattern(_ paint: Paint, coverage: [UInt8]) {
        guard let pattern = paint.pattern else { return }
        let api = "CGContext.setFillPattern(_:colorComponents:)"
        let covered = coverage.indices.contains {
            Self.coverageProduct(coverage[$0], state.clip?[$0] ?? 255) != 0
        }
        guard covered else { return }
        // The half-float bitmap composites no group.
        guard storedBitsPerComponent == 8 else { nashiUnimplemented(api) }
        guard let group = patternGroup(pattern, paint: paint, api: api) else { return }
        // Drawing into a layer is clipped as it is drawn, and ending the layer
        // counts on that: the group gets the shape's and the clip's coverage.
        let bytes = group.assumingMemoryBound(to: UInt8.self)
        for index in coverage.indices {
            let amount = Self.coverageProduct(coverage[index], state.clip?[index] ?? 255)
            guard amount != 255 else { continue }
            for channel in index * 4..<index * 4 + 4 {
                bytes[channel] = Self.coverageProduct(bytes[channel], amount)
            }
        }
        saveGState()
        state.alpha *= paint.alpha
        layers.append(TransparencyLayer(storage: group, mask: coverage))
        saveGState()
        endTransparencyLayer()
        restoreGState()
    }

    // The lattice of the pattern as premultiplied RGBA over the whole bitmap,
    // or nil where nothing is painted (U4). The caller frees it.
    private func patternGroup(_ pattern: CGPattern, paint: Paint,
                              api: String) -> UnsafeMutableRawPointer? {
        let bounds = pattern.bounds
        let xStep = abs(pattern.xStep), yStep = abs(pattern.yStep)
        guard let draw = pattern.drawPattern, !bounds.isNull, bounds.width != 0, bounds.height != 0,
              xStep != 0, yStep != 0 else { return nil }
        // The phase follows the matrix, in the default space (U23).
        let toDevice = pattern.matrix
            .concatenating(CGAffineTransform(translationX: state.patternPhase.width,
                                             y: state.patternPhase.height))
            .concatenating(patternBase)
        // U10 and U13: one period of the lattice is drawn, and clipped to the
        // bounds only where they are the larger.
        let cell = CGRect(x: bounds.minX, y: bounds.minY,
                          width: max(bounds.width, xStep), height: max(bounds.height, yStep))
        guard [toDevice.a, toDevice.b, toDevice.c, toDevice.d, toDevice.tx, toDevice.ty,
               cell.minX, cell.minY, cell.width, cell.height, xStep, yStep].allSatisfy({ $0.isFinite })
        else { nashiUnimplemented(api) }
        guard toDevice.a * toDevice.d - toDevice.b * toDevice.c != 0 else { return nil }

        var u = CGPoint(x: toDevice.a * xStep, y: toDevice.b * xStep)
        var v = CGPoint(x: toDevice.c * yStep, y: toDevice.d * yStep)
        guard hypot(Double(u.x), Double(u.y)) >= 1, hypot(Double(v.x), Double(v.y)) >= 1
        else { nashiUnimplemented(api) }
        var linear = CGAffineTransform(a: toDevice.a, b: toDevice.b, c: toDevice.c, d: toDevice.d,
                                       tx: 0, ty: 0)
        // U14–U16: constant spacing puts the steps on whole pixels and distorts
        // the cell to match; no distortion rounds each cell's position instead.
        if pattern.tiling != .noDistortion {
            u = CGPoint(x: u.x.rounded(), y: u.y.rounded())
            v = CGPoint(x: v.x.rounded(), y: v.y.rounded())
            linear = CGAffineTransform(a: u.x / xStep, b: u.y / xStep, c: v.x / yStep, d: v.y / yStep,
                                       tx: 0, ty: 0)
        }
        let determinant = u.x * v.y - u.y * v.x
        guard determinant != 0 else { nashiUnimplemented(api) }

        let box = cell.applying(linear)
        let fraction = CGPoint(x: toDevice.tx - toDevice.tx.rounded(.down),
                               y: toDevice.ty - toDevice.ty.rounded(.down))
        let low = CGPoint(x: (box.minX + fraction.x).rounded(.down),
                          y: (box.minY + fraction.y).rounded(.down))
        let size = CGSize(width: (box.maxX + fraction.x).rounded(.up) - low.x,
                          height: (box.maxY + fraction.y).rounded(.up) - low.y)
        // Where the cell (0, 0) has its lower left pixel.
        let base = CGPoint(x: toDevice.tx.rounded(.down) + low.x, y: toDevice.ty.rounded(.down) + low.y)
        guard size.width <= 16_384, size.height <= 16_384, size.width * size.height <= 16_777_216
        else { nashiUnimplemented(api) }
        let tileWidth = max(1, Int(size.width)), tileHeight = max(1, Int(size.height))

        // The cells that can reach the bitmap, from the corners of the range of
        // positions whose tile meets it.
        var first = CGPoint(x: CGFloat.infinity, y: CGFloat.infinity)
        var last = CGPoint(x: -CGFloat.infinity, y: -CGFloat.infinity)
        for x in [-CGFloat(tileWidth), CGFloat(pixelWidth)] {
            for y in [-CGFloat(tileHeight), CGFloat(pixelHeight)] {
                let dx = x - base.x, dy = y - base.y
                let i = (dx * v.y - dy * v.x) / determinant
                let j = (dy * u.x - dx * u.y) / determinant
                first = CGPoint(x: min(first.x, i.rounded(.down) - 1), y: min(first.y, j.rounded(.down) - 1))
                last = CGPoint(x: max(last.x, i.rounded(.up) + 1), y: max(last.y, j.rounded(.up) + 1))
            }
        }
        let count = (last.x - first.x + 1) * (last.y - first.y + 1)
        guard count <= 4_194_304, count * CGFloat(tileWidth * tileHeight) <= 1_073_741_824,
              abs(first.x) <= 1e15, abs(first.y) <= 1e15, abs(last.x) <= 1e15, abs(last.y) <= 1e15
        else { nashiUnimplemented(api) }

        let transform = linear.concatenating(CGAffineTransform(translationX: fraction.x - low.x,
                                                               y: fraction.y - low.y))
        let tile = patternTile(pattern, draw: draw, paint: paint, width: tileWidth, height: tileHeight,
                               transform: transform, cell: cell, api: api)
        let (pixels, overflow) = pixelWidth.multipliedReportingOverflow(by: pixelHeight)
        guard !overflow, pixels <= Int.max / 4, let buffer = calloc(pixels, 4) else {
            nashiUnimplemented(api)
        }
        let group = buffer.assumingMemoryBound(to: UInt8.self)
        // U12: the cell further up or right is drawn later.
        for j in Int(first.y)...Int(last.y) {
            for i in Int(first.x)...Int(last.x) {
                let x = base.x + (CGFloat(i) * u.x + CGFloat(j) * v.x).rounded()
                let y = base.y + (CGFloat(i) * u.y + CGFloat(j) * v.y).rounded()
                guard x > -CGFloat(tileWidth), x < CGFloat(pixelWidth),
                      y > -CGFloat(tileHeight), y < CGFloat(pixelHeight) else { continue }
                let left = Int(x), bottom = Int(y)
                for row in max(0, -bottom)..<min(tileHeight, pixelHeight - bottom) {
                    for column in max(0, -left)..<min(tileWidth, pixelWidth - left) {
                        // Both bitmaps store the top row first.
                        let source = ((tileHeight - 1 - row) * tileWidth + column) * 4
                        let target = ((pixelHeight - 1 - bottom - row) * pixelWidth + left + column) * 4
                        let kept = 255 - Int(tile[source + 3])
                        for channel in 0..<4 {
                            let behind = (Int(group[target + channel]) * kept + 127) / 255
                            group[target + channel] = UInt8(clamping: Int(tile[source + channel]) + behind)
                        }
                    }
                }
            }
        }
        return buffer
    }

    // One cell as the callback draws it, as premultiplied RGBA.
    private func patternTile(_ pattern: CGPattern, draw: CGPatternDrawPatternCallback, paint: Paint,
                             width: Int, height: Int, transform: CGAffineTransform, cell: CGRect,
                             api: String) -> [UInt8] {
        let alphaOnly = storedAlphaInfo == .alphaOnly
        let gray = storedColorSpace?.model == .monochrome
        let alpha: CGImageAlphaInfo = alphaOnly ? .alphaOnly : .premultipliedLast
        let pixelBytes = alphaOnly ? 1 : gray ? 2 : 4
        guard let space = storedColorSpace,
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * pixelBytes, space: space,
                                      bitmapInfo: alpha.rawValue) else { nashiUnimplemented(api) }
        context.state.transform = transform
        context.patternBase = transform
        context.clip(to: cell)
        // U37: the line width of the painting context reaches the cell. U31 and
        // U40: a stencil's cell starts in the color the pattern is painted in.
        context.state.lineWidth = state.lineWidth
        if !pattern.isColored {
            context.state.fill = Paint(red: paint.red, green: paint.green, blue: paint.blue)
            context.state.stroke = context.state.fill
        }
        draw(pattern.info, context)
        while !context.layers.isEmpty { context.endTransparencyLayer() }
        let bytes = context.drawingStorage.assumingMemoryBound(to: UInt8.self)
        var result = [UInt8](repeating: 0, count: width * height * 4)
        for index in 0..<width * height {
            let source = index * pixelBytes
            switch pixelBytes {
            case 4:
                for channel in 0..<4 { result[index * 4 + channel] = bytes[source + channel] }
            case 2:
                for channel in 0..<3 { result[index * 4 + channel] = bytes[source] }
                result[index * 4 + 3] = bytes[source + 1]
            default:
                result[index * 4 + 3] = bytes[source]
            }
        }
        return result
    }
}
