// SPDX-License-Identifier: Apache-2.0

// API declarations from docs/spec/CoreGraphics/BitmapContext.md.
internal import NashiRuntime
internal import CNashiPixman
import Glibc

public final class CGContext: Hashable {
    private struct RectClip {
        let inverse: CGAffineTransform?
        let rects: [CGRect]

        func contains(_ point: CGPoint) -> Bool {
            guard let inverse else { return false }
            let local = point.applying(inverse)
            return rects.contains { !$0.isEmpty && ($0.isInfinite || $0.contains(local)) }
        }
    }

    private struct State {
        var transform = CGAffineTransform.identity
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var colorAlpha: CGFloat = 1
        var alpha: CGFloat = 1
        var blend = CGBlendMode.normal
        var clips: [RectClip] = []
    }

    private struct TransparencyLayer {
        let storage: UnsafeMutableRawPointer
        let state: State
    }

    private var state = State()
    private var stack: [State] = []
    private var layers: [TransparencyLayer] = []
    private let storage: UnsafeMutableRawPointer
    private let ownsStorage: Bool
    public let width: Int
    public let height: Int
    public let bitsPerComponent: Int
    public let bitsPerPixel: Int
    public let bytesPerRow: Int
    public let colorSpace: CGColorSpace?
    public let bitmapInfo: CGBitmapInfo
    public let alphaInfo: CGImageAlphaInfo

    public init?(data: UnsafeMutableRawPointer?, width: Int, height: Int,
                 bitsPerComponent: Int, bytesPerRow: Int, space: CGColorSpace,
                 bitmapInfo: UInt32) {
        let alpha = CGImageAlphaInfo(rawValue: bitmapInfo & 31)!
        let order = bitmapInfo & ~UInt32(31)
        guard width > 0, height > 0 else { return nil }
        if bitsPerComponent == 5, space == CGColorSpaceCreateDeviceRGB(),
           alpha == .premultipliedLast, order == 0 { return nil }
        let rgb = space == CGColorSpaceCreateDeviceRGB() || space.name == CGColorSpace.sRGB
        let gray = space == CGColorSpaceCreateDeviceGray()
        guard bitsPerComponent == 8, rgb || gray, alpha.rawValue <= 7,
              [UInt32(0), 4096, 8192, 12288, 16384].contains(order) else {
            nashiUnimplemented("CGContext.init(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:)")
        }
        let rgbFormat = rgb && [UInt32(1), 2, 5, 6].contains(alpha.rawValue)
            && (order == 0 || order == 8192 || order == CGBitmapInfo.byteOrder32Big.rawValue)
        let grayFormat = gray && [UInt32(0), 1, 5, 7].contains(alpha.rawValue) && order == 0
        guard rgbFormat || grayFormat, data == nil || bytesPerRow != 0 else { return nil }
        let pixelBytes = rgb ? 4 : (alpha.rawValue == 0 || alpha.rawValue == 7 ? 1 : 2)
        let (minimum, overflow) = width.multipliedReportingOverflow(by: pixelBytes)
        guard !overflow, minimum <= Int.max - 31 else { return nil }
        let stride = bytesPerRow == 0 && data == nil ? (minimum + 31) & ~31 : bytesPerRow
        guard stride >= minimum, stride % pixelBytes == 0 else { return nil }
        let (size, sizeOverflow) = stride.multipliedReportingOverflow(by: height)
        guard !sizeOverflow, let memory = data ?? calloc(1, size) else { return nil }
        storage = memory
        ownsStorage = data == nil
        self.width = width
        self.height = height
        self.bitsPerComponent = bitsPerComponent
        bitsPerPixel = pixelBytes * 8
        self.bytesPerRow = stride
        colorSpace = space
        self.bitmapInfo = CGBitmapInfo(rawValue: bitmapInfo)
        alphaInfo = alpha
    }

    deinit {
        for layer in layers { free(layer.storage) }
        if ownsStorage { free(storage) }
    }

    private var drawingStorage: UnsafeMutableRawPointer { layers.last?.storage ?? storage }
    private var drawingStride: Int { layers.isEmpty ? bytesPerRow : width * 4 }
    private var drawingPixelBytes: Int { layers.isEmpty ? bitsPerPixel / 8 : 4 }
    private var drawingAlphaInfo: CGImageAlphaInfo { layers.isEmpty ? alphaInfo : .premultipliedLast }
    private var drawingLittleEndian: Bool { layers.isEmpty && bitmapInfo.rawValue & ~UInt32(31) == 8192 }

    private func isInsideClip(_ point: CGPoint) -> Bool {
        state.clips.allSatisfy { $0.contains(point) }
    }

    public static func == (lhs: CGContext, rhs: CGContext) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    public var data: UnsafeMutableRawPointer? { storage }
    public var ctm: CGAffineTransform { state.transform }
    public var boundingBoxOfClipPath: CGRect { nashiUnimplemented("CGContext.boundingBoxOfClipPath") }
    public var isPathEmpty: Bool { nashiUnimplemented("CGContext.isPathEmpty") }

    private static func clamp(_ value: CGFloat) -> CGFloat {
        value.isNaN ? 0 : min(1, max(0, value))
    }

    public func setFillColor(_ color: CGColor) {
        guard let destination = colorSpace,
              let converted = color.converted(to: destination, intent: .defaultIntent, options: nil),
              let components = converted.components else {
            nashiUnimplemented("CGContext.setFillColor(_:)")
        }
        if destination.model == .monochrome {
            setFillColor(gray: components[0], alpha: converted.alpha)
        } else {
            setFillColor(red: components[0], green: components[1], blue: components[2], alpha: converted.alpha)
        }
    }
    public func setFillColor(gray: CGFloat, alpha: CGFloat) {
        let component = Self.clamp(gray)
        state.red = component
        state.green = component
        state.blue = component
        state.colorAlpha = Self.clamp(alpha)
    }
    public func setFillColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        state.red = Self.clamp(red)
        state.green = Self.clamp(green)
        state.blue = Self.clamp(blue)
        state.colorAlpha = Self.clamp(alpha)
        if let space = colorSpace, space.model == .monochrome {
            let color = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(),
                                components: [state.red, state.green, state.blue, 1])!
            let gray = color.converted(to: space, intent: .defaultIntent, options: nil)!.components![0]
            state.red = Self.clamp(gray)
            state.green = state.red
            state.blue = state.red
        }
    }
    public func setAlpha(_ alpha: CGFloat) { state.alpha = Self.clamp(alpha) }
    public func setBlendMode(_ mode: CGBlendMode) {
        guard mode == .normal || mode == .copy else { nashiUnimplemented("CGContext.setBlendMode(_:)") }
        state.blend = mode
    }
    public func fill(_ rect: CGRect) { fill([rect]) }
    public func fill(_ rects: [CGRect]) { draw(rects, clear: false) }
    public func clear(_ rect: CGRect) { draw([rect], clear: true) }

    // Rectangle interiors are sampled in user space. Edge coverage is a later area.
    private func draw(_ rects: [CGRect], clear: Bool) {
        let determinant = ctm.a * ctm.d - ctm.b * ctm.c
        guard determinant.isFinite, determinant != 0, ctm.tx.isFinite, ctm.ty.isFinite else { return }
        let inverse = ctm.inverted()
        let rects = rects.filter { !$0.isEmpty }
        guard !rects.isEmpty else { return }
        guard let w = Int32(exactly: width), let h = Int32(exactly: height),
              let stride = Int32(exactly: drawingStride) else {
            nashiUnimplemented(clear ? "CGContext.clear(_:)" : "CGContext.fill(_:)")
        }
        let monochrome = drawingPixelBytes != 4
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let littleEndian = drawingLittleEndian
        let format: pixman_format_code_t
        if littleEndian {
            format = first ? PIXMAN_a8r8g8b8 : PIXMAN_r8g8b8a8
        } else {
            format = first ? PIXMAN_b8g8r8a8 : PIXMAN_a8b8g8r8
        }
        let alpha = clear ? 0 : state.colorAlpha * state.alpha
        func channel(_ value: CGFloat) -> UInt16 { UInt16((value * alpha * 255).rounded()) * 257 }
        var color = pixman_color_t(red: channel(state.red), green: channel(state.green),
                                  blue: channel(state.blue), alpha: channel(1))
        let destination = monochrome ? nil
            : pixman_image_create_bits(format, w, h, drawingStorage.assumingMemoryBound(to: UInt32.self), stride)
        let source = monochrome ? nil : pixman_image_create_solid_fill(&color)
        defer {
            if let destination { pixman_image_unref(destination) }
            if let source { pixman_image_unref(source) }
        }
        guard monochrome || (source != nil && destination != nil) else {
            nashiUnimplemented(clear ? "CGContext.clear(_:)" : "CGContext.fill(_:)")
        }
        let operation = clear || state.blend == .copy ? PIXMAN_OP_SRC : PIXMAN_OP_OVER
        let pixelBytes = drawingPixelBytes
        let alphaOnly = drawingAlphaInfo.rawValue == 7
        let sourceGray = UInt8(color.red >> 8)
        let sourceAlpha = UInt8(color.alpha >> 8)
        let complement = operation == PIXMAN_OP_SRC ? 0 : 255 - Int(sourceAlpha)
        // Packed gray samples are consistent with truncating the destination contribution.
        func grayBlend(_ source: UInt8, _ destination: UInt8) -> UInt8 {
            UInt8(clamping: Int(source) + Int(destination) * complement / 255)
        }
        for row in 0..<height {
            let bitmapRow = drawingStorage.advanced(by: row * drawingStride).assumingMemoryBound(to: UInt8.self)
            var start: Int?
            for x in 0...width {
                let devicePoint = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(height - row) - 0.5)
                let point = devicePoint.applying(inverse)
                let covered = x < width && isInsideClip(devicePoint)
                    && rects.contains { $0.isInfinite || $0.contains(point) }
                if covered {
                    if start == nil { start = x }
                } else if let first = start {
                    if let source, let destination {
                        // Pixman's source extents, including padding, must fit in signed 16 bits.
                        let maximumRun = 16_384
                        var column = first
                        while column < x {
                            let count = min(x - column, maximumRun)
                            pixman_image_composite32(operation, source, nil, destination,
                                                    0, 0, 0, 0, Int32(column), Int32(row), Int32(count), 1)
                            column += count
                        }
                    } else {
                        for column in first..<x {
                            let offset = column * pixelBytes
                            let component = alphaOnly ? sourceAlpha : sourceGray
                            bitmapRow[offset] = grayBlend(component, bitmapRow[offset])
                            if pixelBytes == 2 {
                                bitmapRow[offset + 1] = grayBlend(sourceAlpha, bitmapRow[offset + 1])
                            }
                        }
                    }
                    start = nil
                }
            }
        }
    }
    public func fillEllipse(in rect: CGRect) { nashiUnimplemented("CGContext.fillEllipse(in:)") }
    public func saveGState() { stack.append(state) }
    public func restoreGState() { if let saved = stack.popLast() { state = saved } }
    public func translateBy(x tx: CGFloat, y ty: CGFloat) { concatenate(CGAffineTransform(translationX: tx, y: ty)) }
    public func scaleBy(x sx: CGFloat, y sy: CGFloat) { concatenate(CGAffineTransform(scaleX: sx, y: sy)) }
    public func rotate(by angle: CGFloat) { concatenate(CGAffineTransform(rotationAngle: angle)) }
    public func concatenate(_ transform: CGAffineTransform) { state.transform = transform.concatenating(state.transform) }
    public func clip(to rect: CGRect) { clip(to: [rect]) }
    public func clip(to rects: [CGRect]) {
        guard !rects.isEmpty else { return }
        let determinant = ctm.a * ctm.d - ctm.b * ctm.c
        let inverse = determinant.isFinite && determinant != 0 && ctm.tx.isFinite && ctm.ty.isFinite
            ? ctm.inverted() : nil
        state.clips.append(RectClip(inverse: inverse, rects: rects))
    }

    public func beginTransparencyLayer(auxiliaryInfo: CFDictionary?) {
        let (pixels, overflow) = width.multipliedReportingOverflow(by: height)
        guard !overflow, pixels <= Int.max / 4, let buffer = calloc(pixels, 4) else {
            nashiUnimplemented("CGContext.beginTransparencyLayer(auxiliaryInfo:)")
        }
        layers.append(TransparencyLayer(storage: buffer, state: state))
        state.alpha = 1
        state.blend = .normal
    }

    public func endTransparencyLayer() {
        guard let layer = layers.popLast() else { return }
        defer { free(layer.storage) }
        state = layer.state
        let source = layer.storage.assumingMemoryBound(to: UInt8.self)
        let destination = drawingStorage.assumingMemoryBound(to: UInt8.self)
        let pixelBytes = drawingPixelBytes
        let first = drawingAlphaInfo.rawValue == 2 || drawingAlphaInfo.rawValue == 6
        let order = first ? [3, 0, 1, 2] : [0, 1, 2, 3]
        let channels: [Int]
        if pixelBytes == 4 {
            channels = drawingLittleEndian ? Array(order.reversed()) : order
        } else if drawingAlphaInfo.rawValue == 7 {
            channels = [3]
        } else {
            channels = pixelBytes == 2 ? [0, 3] : [0]
        }
        for row in 0..<height {
            for x in 0..<width {
                let point = CGPoint(x: CGFloat(x) + 0.5, y: CGFloat(height - row) - 0.5)
                guard isInsideClip(point) else { continue }
                let offset = (row * width + x) * 4
                let target = row * drawingStride + x * pixelBytes
                let alpha = Int((CGFloat(source[offset + 3]) * state.alpha).rounded())
                let complement = state.blend == .copy ? 0 : 255 - alpha
                for (index, channel) in channels.enumerated() {
                    let value = Int((CGFloat(source[offset + channel]) * state.alpha).rounded())
                    let behind = (Int(destination[target + index]) * complement + 127) / 255
                    destination[target + index] = UInt8(clamping: value + behind)
                }
            }
        }
    }
    public func clip(using rule: CGPathFillRule = .winding) { nashiUnimplemented("CGContext.clip(using:)") }
    public func resetClip() { nashiUnimplemented("CGContext.resetClip()") }
    public func beginPath() { nashiUnimplemented("CGContext.beginPath()") }
    public func move(to point: CGPoint) { nashiUnimplemented("CGContext.move(to:)") }
    public func addLine(to point: CGPoint) { nashiUnimplemented("CGContext.addLine(to:)") }
    public func addRect(_ rect: CGRect) { nashiUnimplemented("CGContext.addRect(_:)") }
    public func addEllipse(in rect: CGRect) { nashiUnimplemented("CGContext.addEllipse(in:)") }
    public func addPath(_ path: CGPath) { nashiUnimplemented("CGContext.addPath(_:)") }
    public func closePath() { nashiUnimplemented("CGContext.closePath()") }
    public func fillPath(using rule: CGPathFillRule = .winding) { nashiUnimplemented("CGContext.fillPath(using:)") }
}

public class CGPath: Hashable {
    // Internal superclass initializer for the mutable subclass.
    fileprivate init() {}

    public init(rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(rect:transform:)")
    }
    public init(ellipseIn rect: CGRect, transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(ellipseIn:transform:)")
    }
    public init(roundedRect rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                transform: UnsafePointer<CGAffineTransform>?) {
        nashiUnimplemented("CGPath.init(roundedRect:cornerWidth:cornerHeight:transform:)")
    }

    public static func == (lhs: CGPath, rhs: CGPath) -> Bool { nashiUnimplemented("CGPath.==") }
    public func hash(into hasher: inout Hasher) { nashiUnimplemented("CGPath.hash(into:)") }
}

public final class CGMutablePath: CGPath {
    public override init() { nashiUnimplemented("CGMutablePath.init()") }
    public func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addRect(_:transform:)")
    }
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addEllipse(in:transform:)")
    }
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat,
                               transform: CGAffineTransform = .identity) {
        nashiUnimplemented("CGMutablePath.addRoundedRect(in:cornerWidth:cornerHeight:transform:)")
    }
}

// Raw values from BitmapContext/enum_values (spec memo U6).
public enum CGPathFillRule: Int {
    case winding = 0
    case evenOdd = 1
}

@frozen
public struct CGBlendMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int32
    public init?(rawValue: Int32) { self.rawValue = rawValue }

    public static let normal = Self(rawValue: 0)!
    public static let copy = Self(rawValue: 17)!
}

@frozen
public struct CGImageAlphaInfo: RawRepresentable, Hashable, Sendable, BitwiseCopyable,
    CaseIterable, CustomDebugStringConvertible {
    public let rawValue: UInt32
    public init?(rawValue: UInt32) { self.rawValue = rawValue }

    public static let premultipliedLast = Self(rawValue: 1)!
    public static let premultipliedFirst = Self(rawValue: 2)!
    public static let last = Self(rawValue: 3)!
    public static let noneSkipLast = Self(rawValue: 5)!

    // The complete ordered domain is recorded by alpha_case_collection (memo U6).
    public static var allCases: [Self] { (UInt32(0)...7).map { Self(rawValue: $0)! } }
    public var debugDescription: String { nashiUnimplemented("CGImageAlphaInfo.debugDescription") }
}

@frozen
public struct CGBitmapInfo: OptionSet, Sendable, BitwiseCopyable,
    CustomDebugStringConvertible, CustomReflectable {
    public let rawValue: UInt32
    public init(rawValue: UInt32) { self.rawValue = rawValue }

    public static let byteOrder32Big = Self(rawValue: 16384)
    public var debugDescription: String { nashiUnimplemented("CGBitmapInfo.debugDescription") }
    public var customMirror: Mirror { nashiUnimplemented("CGBitmapInfo.customMirror") }
}
