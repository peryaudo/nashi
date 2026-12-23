// SPDX-License-Identifier: Apache-2.0

// Functions and shadings, and their drawing, from docs/spec/CoreGraphics/Shading.md.
internal import NashiRuntime
internal import Synchronization

public typealias CGFunctionEvaluateCallback =
    @convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CGFloat>, UnsafeMutablePointer<CGFloat>) -> Void
public typealias CGFunctionReleaseInfoCallback = @convention(c) (UnsafeMutableRawPointer?) -> Void

public struct CGFunctionCallbacks: BitwiseCopyable, Sendable {
    public var version: UInt32
    public var evaluate: CGFunctionEvaluateCallback?
    public var releaseInfo: CGFunctionReleaseInfoCallback?

    public init() { self.init(version: 0, evaluate: nil, releaseInfo: nil) }

    public init(version: UInt32, evaluate: CGFunctionEvaluateCallback?,
                releaseInfo: CGFunctionReleaseInfoCallback?) {
        self.version = version
        self.evaluate = evaluate
        self.releaseInfo = releaseInfo
    }
}

public final class CGFunction: Hashable {
    private let info: UnsafeMutableRawPointer?
    private let evaluateCallback: CGFunctionEvaluateCallback
    private let releaseInfo: CGFunctionReleaseInfoCallback?
    let domainDimension: Int
    let rangeDimension: Int
    let domain: [CGFloat]?
    private let range: [CGFloat]?

    public static var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGFunction.self)) }

    // U3, U5: no object without an evaluator or with a dimension of zero.
    public init?(info: UnsafeMutableRawPointer?, domainDimension: Int, domain: UnsafePointer<CGFloat>?,
                 rangeDimension: Int, range: UnsafePointer<CGFloat>?,
                 callbacks: UnsafePointer<CGFunctionCallbacks>) {
        guard domainDimension != 0, rangeDimension != 0, let evaluate = callbacks.pointee.evaluate else { return nil }
        func bounds(_ values: UnsafePointer<CGFloat>?, _ dimension: Int) -> [CGFloat]? {
            guard let values else { return nil }
            guard dimension <= Int.max / 2 else {
                nashiUnimplemented("CGFunction.init(info:domainDimension:domain:rangeDimension:range:callbacks:)")
            }
            return Array(UnsafeBufferPointer(start: values, count: 2 * max(0, dimension)))
        }
        self.info = info
        evaluateCallback = evaluate
        releaseInfo = callbacks.pointee.releaseInfo
        self.domainDimension = domainDimension
        self.rangeDimension = rangeDimension
        self.domain = bounds(domain, domainDimension)
        self.range = bounds(range, rangeDimension)
    }

    deinit { releaseInfo?(info) }

    // The outputs for one input, each clipped to its range.
    func callAsFunction(_ input: CGFloat) -> [CGFloat] {
        var input = input
        var output = [CGFloat](repeating: 0, count: rangeDimension)
        output.withUnsafeMutableBufferPointer { evaluateCallback(info, &input, $0.baseAddress!) }
        if let range {
            for i in output.indices {
                if output[i] < range[2 * i] { output[i] = range[2 * i] }
                else if output[i] > range[2 * i + 1] { output[i] = range[2 * i + 1] }
            }
        }
        return output
    }

    public static func == (lhs: CGFunction, rhs: CGFunction) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

// The function's colors at the centers of the cells of one ramp (U20, U22).
private struct ShadingColors {
    let cells: RampCells
    // Cells 0 through `count` + 1, then the start of the ramp itself.
    let values: [[CGFloat]]

    // `t` is a parameter of the ramp, below 0 or above 1 in an extension.
    subscript(t: Double) -> [CGFloat] {
        if t == 0 { return values[values.count - 1] }
        if t < 0 { return values[0] }
        return values[t > 1 ? values.count - 2 : Int(cells.cell(t))]
    }
}

public final class CGShading: Hashable {
    private enum Geometry {
        case axial(start: CGPoint, end: CGPoint)
        case radial(start: CGPoint, startRadius: CGFloat, end: CGPoint, endRadius: CGFloat)
    }

    // A drawing's colors stay in use while the context that evaluated them lives.
    private struct Kept: @unchecked Sendable {
        weak var context: CGContext?
        let space: CGColorSpace
        let colors: ShadingColors
    }

    private let geometry: Geometry
    private let space: CGColorSpace
    private let function: CGFunction
    private let extensions: GradientExtensions
    // Contexts on different threads may draw one shading. The lock is never held
    // while a callback or a context's deinitializer can run.
    private let kept = Mutex<Kept?>(nil)
    public let contentHeadroom: Float

    public static var typeID: CFTypeID { UInt(bitPattern: ObjectIdentifier(CGShading.self)) }

    private init?(_ geometry: Geometry, space: CGColorSpace, function: CGFunction,
                  extendStart: Bool, extendEnd: Bool, headroom: Float?, member: String) {
        // U14: more outputs than the color and its alpha are refused.
        if function.rangeDimension > space.numberOfComponents + 1 { return nil }
        guard space.model == .rgb || space.model == .monochrome, space.componentRange != .unknown else {
            nashiUnimplemented(member)
        }
        self.geometry = geometry
        self.space = space
        self.function = function
        var extensions: GradientExtensions = []
        if extendStart { extensions.insert(.before) }
        if extendEnd { extensions.insert(.after) }
        self.extensions = extensions
        contentHeadroom = headroom ?? (space.componentRange == .unbounded ? 0 : 1)
    }

    public convenience init?(axialSpace space: CGColorSpace, start: CGPoint, end: CGPoint,
                             function: CGFunction, extendStart: Bool, extendEnd: Bool) {
        self.init(.axial(start: start, end: end), space: space, function: function,
                  extendStart: extendStart, extendEnd: extendEnd, headroom: nil,
                  member: "CGShading.init(axialSpace:start:end:function:extendStart:extendEnd:)")
    }

    public convenience init?(radialSpace space: CGColorSpace, start: CGPoint, startRadius: CGFloat,
                             end: CGPoint, endRadius: CGFloat, function: CGFunction,
                             extendStart: Bool, extendEnd: Bool) {
        self.init(.radial(start: start, startRadius: startRadius, end: end, endRadius: endRadius),
                  space: space, function: function, extendStart: extendStart, extendEnd: extendEnd, headroom: nil,
                  member: "CGShading.init(radialSpace:start:startRadius:end:endRadius:function:extendStart:extendEnd:)")
    }

    // U40: only an extended space takes a headroom.
    private static func stored(_ headroom: Float, in space: CGColorSpace) -> Float? {
        guard headroom.isFinite, space.componentRange == .unbounded else { return nil }
        return headroom <= 0 ? 0 : max(1, headroom)
    }

    public convenience init?(axialHeadroom headroom: Float, space: CGColorSpace, start: CGPoint, end: CGPoint,
                             function: CGFunction, extendStart: Bool, extendEnd: Bool) {
        guard let headroom = Self.stored(headroom, in: space) else { return nil }
        self.init(.axial(start: start, end: end), space: space, function: function,
                  extendStart: extendStart, extendEnd: extendEnd, headroom: headroom,
                  member: "CGShading.init(axialHeadroom:space:start:end:function:extendStart:extendEnd:)")
    }

    public convenience init?(radialHeadroom headroom: Float, space: CGColorSpace, start: CGPoint,
                             startRadius: CGFloat, end: CGPoint, endRadius: CGFloat, function: CGFunction,
                             extendStart: Bool, extendEnd: Bool) {
        guard let headroom = Self.stored(headroom, in: space) else { return nil }
        self.init(.radial(start: start, startRadius: startRadius, end: end, endRadius: endRadius),
                  space: space, function: function, extendStart: extendStart, extendEnd: extendEnd,
                  headroom: headroom, member: "CGShading.init(radialHeadroom:space:start:startRadius:"
                  + "end:endRadius:function:extendStart:extendEnd:)")
    }

    // The most cells whose colors are evaluated for one ramp.
    private static let cellLimit = 1.0 * 1_048_576

    private func colors(length: Double, for context: CGContext, member: String) -> ShadingColors {
        guard let destination = context.storedColorSpace else { nashiUnimplemented(member) }
        // Device RGB and sRGB share their colors.
        let key = destination == CGColorSpaceCreateDeviceRGB() ? CGColorSpace(name: CGColorSpace.sRGB)! : destination
        if let last = kept.withLock({ $0 }), last.context != nil, last.space == key { return last.colors }
        let cells = RampCells(length: length)
        let domain = function.domain
        guard cells.count <= Self.cellLimit, domain.map({ $0[0].isFinite && $0[1].isFinite && $0[0] <= $0[1] }) ?? true
        else { nashiUnimplemented(member) }
        func value(_ t: Double) -> [CGFloat] {
            var input = CGFloat(t)
            if let domain {
                input = min(domain[1], max(domain[0], domain[0] + input * (domain[1] - domain[0])))
            }
            return function(input)
        }
        var values = (0...Int(cells.count) + 1).map { value(cells.center(ofCell: Double($0))) }
        let atStart = value(0)
        // Where the function has no finite color beyond an end, the extension
        // takes the color at the boundary.
        if !values[0].allSatisfy(\.isFinite) { values[0] = atStart }
        if !values[values.count - 1].allSatisfy(\.isFinite) { values[values.count - 1] = value(1) }
        values.append(atStart)
        let colors = ShadingColors(cells: cells, values: values)
        let latest = Kept(context: context, space: key, colors: colors)
        kept.withLock { $0 = latest }
        return colors
    }

    fileprivate func draw(in context: CGContext) {
        let member = "CGContext.drawShading(_:)"
        // A singular transform paints nothing, as for a gradient.
        guard context.validTransform else { return }
        let length = switch geometry {
        case let .axial(start, end): context.rampLength(from: start, to: end)
        case let .radial(start, startRadius, end, endRadius):
            context.rampLength(from: start, radius: startRadius, to: end, radius: endRadius)
        }
        guard length.isFinite else { return }
        // The shadow of a shading is not determined.
        guard context.state.shadow == nil else { nashiUnimplemented("CGContext.setShadow(offset:blur:color:)") }
        // Half-float bitmaps are not determined.
        guard function.domainDimension == 1,
              function.rangeDimension == space.numberOfComponents + 1,
              context.drawingPixelBytes != 8 else { nashiUnimplemented(member) }
        let colors = colors(length: length, for: context, member: member)
        func parameter(_ point: CGPoint) -> Double? {
            let at = (Double(point.x), Double(point.y))
            let t: Double? = switch geometry {
            case let .axial(start, end):
                GradientGeometry.linear(at: at, start: (Double(start.x), Double(start.y)),
                                        end: (Double(end.x), Double(end.y)))
            case let .radial(start, startRadius, end, endRadius):
                GradientGeometry.radial(at: at, start: (Double(start.x), Double(start.y)),
                                        startRadius: Double(startRadius), end: (Double(end.x), Double(end.y)),
                                        endRadius: Double(endRadius), extensionOptions: extensions)
            }
            guard let t, extensions.location(t) != nil else { return nil }
            return t
        }
        func color(_ t: Double) -> [CGFloat] {
            let value = colors[t]
            guard value.allSatisfy(\.isFinite) else { nashiUnimplemented(member) }
            return value
        }
        // A headroom above 1 in a floating-point bitmap is not determined.
        if context.drawingPixelBytes == 16 {
            guard contentHeadroom <= 1 else { nashiUnimplemented(member) }
            context.paintFloatComponents(member: member) { point in
                parameter(point).map { context.rampColor(color($0), in: space, member: member) }
            }
            return
        }
        let mapping = HeadroomMapping(headroom: contentHeadroom, space: space,
                                      destination: context.storedColorSpace, member: member)
        var sources: [[CGFloat]: BlendPixel] = [:]
        context.paintSources { point in
            guard let t = parameter(point) else { return nil }
            let value = color(t)
            if let known = sources[value] { return known }
            let source = context.pixel(mapping?.map(value, member: member) ?? value, in: space, member: member)
            sources[value] = source
            return source
        }
    }

    public static func == (lhs: CGShading, rhs: CGShading) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

extension CGContext {
    // The 32-bit format the oracle records: extended sRGB, premultiplied last, little endian (U26).
    static func isFloatFormat(bitsPerComponent: Int, space: CGColorSpace, bitmapInfo: UInt32) -> Bool {
        bitsPerComponent == 32 && space.name == CGColorSpace.extendedSRGB
            && bitmapInfo == CGImageAlphaInfo.premultipliedLast.rawValue
                | CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    }

    public func drawShading(_ shading: CGShading) { shading.draw(in: self) }

    // Paints a 32-bit floating-point bitmap, whose components are not limited to the unit range.
    fileprivate func paintFloatComponents(member: String,
                                          _ color: (CGPoint) -> (components: [CGFloat], alpha: CGFloat)?) {
        guard blendOperation == .normal || blendOperation == .copy else { nashiUnimplemented(member) }
        painted = true
        forEachClippedPixel { row, x, amount, center in
            guard let color = color(center) else { return }
            let alpha = Self.clamp(color.alpha) * state.alpha
            let source = color.components.map { $0 * alpha } + [alpha]
            let coverage = CGFloat(amount) / 255
            let behind = 1 - coverage * (blendOperation == .copy ? 1 : alpha)
            let pixel = drawingStorage.advanced(by: row * drawingStride + x * 16).assumingMemoryBound(to: Float.self)
            for channel in 0..<4 {
                pixel[channel] = Float(Double(source[channel] * coverage + CGFloat(pixel[channel]) * behind))
            }
        }
    }
}
