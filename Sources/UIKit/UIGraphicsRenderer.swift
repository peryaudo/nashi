// SPDX-License-Identifier: Apache-2.0

// The renderer classes with their formats and contexts, from
// docs/spec/UIKit/UIGraphicsImageRenderer.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

public typealias UIGraphicsDrawingActions = (UIGraphicsRendererContext) -> Void

// Internal Swift ABI entry point defined in CoreGraphics/BitmapContext.swift.
@_silgen_name("_NashiEnableHierarchyCompositing")
private func nashiEnableHierarchyCompositing(_ context: CGContext)

private struct NoRendererContext: Error {}

@objc(UIGraphicsRendererFormat)
open class UIGraphicsRendererFormat: NSObject, NSCopying {
    // Memo U1 and U6: zero except in the format a renderer holds.
    open fileprivate(set) var bounds: CGRect = .zero

    open class func `default`() -> Self { unsafeDowncast((self as NSObject.Type).init(), to: Self.self) }
    // Memo U1: the pinned screen gives the same values as `default()`.
    open class func preferred() -> Self { `default`() }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIGraphicsRendererFormat
        nashiCopy(into: copy)
        return copy
    }

    internal func nashiCopy(into copy: UIGraphicsRendererFormat) { copy.bounds = bounds }
}

@objc(UIGraphicsImageRendererFormat)
open class UIGraphicsImageRendererFormat: UIGraphicsRendererFormat {
    // UIGraphicsImageRenderer memo U2 records an open raw-value domain.
    @frozen public struct Range: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public static let unspecified = Self(rawValue: -1)!
        public static let automatic = Self(rawValue: 0)!
        public static let extended = Self(rawValue: 1)!
        public static let standard = Self(rawValue: 2)!
    }

    // UIGraphicsImageRenderer memo U1: pinned screen scale and standalone defaults.
    open var scale: CGFloat = 3
    open var opaque: Bool = false
    open var preferredRange: Range = .automatic
    // Memo U3.
    open var prefersExtendedRange: Bool {
        get { preferredRange == .automatic || preferredRange == .extended }
        set { preferredRange = newValue ? .extended : .standard }
    }
    // False as recorded: docs/spec/UIKit/UIGraphicsImageRenderer.md U1 and U4.
    open var supportsHighDynamicRange: Bool { false }

    // No trait collection here carries a display scale or gamut, and unset traits
    // give the defaults (memo U4).
    public convenience init(for traitCollection: UITraitCollection) { self.init() }

    internal convenience init(imageScale: CGFloat, opaque: Bool) {
        self.init()
        scale = imageScale
        self.opaque = opaque
        preferredRange = .unspecified
    }

    internal override func nashiCopy(into format: UIGraphicsRendererFormat) {
        super.nashiCopy(into: format)
        let copy = format as! UIGraphicsImageRendererFormat
        copy.scale = scale
        copy.opaque = opaque
        copy.preferredRange = preferredRange
    }
}

@objc(UIGraphicsRendererContext)
open class UIGraphicsRendererContext: NSObject {
    // Set by the renderer, which creates the class its subclass names.
    fileprivate var bitmap: CGContext?
    fileprivate var contextFormat: UIGraphicsRendererFormat?

    open var cgContext: CGContext {
        guard let bitmap else { nashiUnimplemented("UIGraphicsRendererContext.cgContext outside a renderer") }
        return bitmap
    }
    open var format: UIGraphicsRendererFormat {
        guard let contextFormat else { nashiUnimplemented("UIGraphicsRendererContext.format outside a renderer") }
        return contextFormat
    }

    // Memo U21–U23: without a mode the rectangle replaces what is under it.
    open func fill(_ rect: CGRect) { fill(rect, blendMode: .copy) }
    open func fill(_ rect: CGRect, blendMode: CGBlendMode) {
        cgContext.saveGState()
        cgContext.setBlendMode(blendMode)
        cgContext.fill(rect)
        cgContext.restoreGState()
    }
    open func stroke(_ rect: CGRect) { stroke(rect, blendMode: .copy) }
    // The line lies inside the rectangle, so one narrower than the line
    // paints nothing; neither does an infinite one (memo U24–U26).
    open func stroke(_ rect: CGRect, blendMode: CGBlendMode) {
        let context = cgContext
        context.saveGState()
        context.setBlendMode(blendMode)
        let inset = context.nashiLineWidth / 2
        context.stroke(rect.isInfinite ? .null : rect.insetBy(dx: inset, dy: inset))
        context.restoreGState()
    }
    // Unlike the Core Graphics clip, a negative extent leaves the clip alone (U27).
    open func clip(to rect: CGRect) {
        if rect.size.width < 0 || rect.size.height < 0 { return }
        cgContext.clip(to: rect)
    }
}

@objc(UIGraphicsImageRendererContext)
open class UIGraphicsImageRendererContext: UIGraphicsRendererContext {
    open var currentImage: UIImage {
        guard let format = format as? UIGraphicsImageRendererFormat, let image = cgContext.makeImage() else {
            nashiUnimplemented("UIGraphicsImageRendererContext.currentImage")
        }
        return UIImage(cgImage: image, scale: nashiGraphicsScale(format.scale), orientation: .up)
    }
}

@objc(UIGraphicsRenderer)
open class UIGraphicsRenderer: NSObject {
    private let rendererFormat: UIGraphicsRendererFormat
    private var reusableContext: CGContext?

    public convenience init(bounds: CGRect) { self.init(bounds: bounds, format: Self.nashiDefaultFormat()) }

    public init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        rendererFormat = format.copy() as! UIGraphicsRendererFormat
        rendererFormat.bounds = bounds
        super.init()
    }

    // Memo U6: the same mutable object on every read.
    open var format: UIGraphicsRendererFormat { rendererFormat }
    open var allowsImageOutput: Bool { nashiAllowsImageOutput }

    open class func context(with format: UIGraphicsRendererFormat) -> CGContext? { nashiMakeContext(format) }
    open class func prepare(_ context: CGContext, with rendererContext: UIGraphicsRendererContext) {
        nashiPrepare(context, rendererContext)
    }
    open class func rendererContextClass() -> AnyClass { nashiContextClass }

    // What a built-in subclass changes about the members above.
    internal var nashiAllowsImageOutput: Bool { nashiUnimplemented("UIGraphicsRenderer.allowsImageOutput") }
    internal class func nashiMakeContext(_ format: UIGraphicsRendererFormat) -> CGContext? {
        nashiUnimplemented("UIGraphicsRenderer.context(with:)")
    }
    internal class func nashiPrepare(_ context: CGContext, _ rendererContext: UIGraphicsRendererContext) {
        nashiUnimplemented("UIGraphicsRenderer.prepare(_:with:)")
    }
    internal class var nashiContextClass: AnyClass { UIGraphicsRendererContext.self }

    internal class func nashiDefaultFormat() -> UIGraphicsRendererFormat { .default() }
    // Memo U36: a plain renderer keeps its context for the next run.
    internal var nashiReusesContext: Bool { true }
    internal var nashiImageScale: CGFloat? { nil }

    open func runDrawingActions(_ drawingActions: (UIGraphicsRendererContext) -> Void,
                                completionActions: ((UIGraphicsRendererContext) -> Void)? = nil) throws {
        guard nashiRun(drawingActions, completionActions) != nil else { throw NoRendererContext() }
    }

    // Draws with a current context, then completes without one (U19, U35, U36);
    // nil when there is no bitmap.
    internal func nashiRun(_ actions: (UIGraphicsRendererContext) -> Void,
                           _ completion: ((UIGraphicsRendererContext) -> Void)? = nil) -> UIGraphicsRendererContext? {
        let contextClass: AnyClass = Self.rendererContextClass()
        guard let context = reusableContext ?? Self.context(with: format) else { return nil }
        if nashiReusesContext { reusableContext = context }
        guard let type = contextClass as? UIGraphicsRendererContext.Type else {
            nashiUnimplemented("UIGraphicsRenderer.rendererContextClass()")
        }
        let rendererContext = (type as NSObject.Type).init() as! UIGraphicsRendererContext
        rendererContext.bitmap = context
        rendererContext.contextFormat = (format.copy() as! UIGraphicsRendererFormat)
        // A kept context goes back to its own state for the next run. A fresh one
        // has no save for the closure's restoreGState to pop (U17).
        if nashiReusesContext { context.saveGState() }
        defer { if nashiReusesContext { context.restoreGState() } }
        Self.prepare(context, with: rendererContext)
        nashiPushContext(context, imageScale: nashiImageScale)
        actions(rendererContext)
        // One pop, whatever the closure left on the stack (U20).
        UIGraphicsPopContext()
        completion?(rendererContext)
        return rendererContext
    }
}

@objc(UIGraphicsImageRenderer)
open class UIGraphicsImageRenderer: UIGraphicsRenderer {
    public typealias DrawingActions = (UIGraphicsImageRendererContext) -> Void

    public convenience init(size: CGSize) { self.init(size: size, format: UIGraphicsImageRendererFormat.default()) }
    public init(size: CGSize, format: UIGraphicsImageRendererFormat) {
        super.init(bounds: CGRect(origin: .zero, size: size), format: format)
    }
    public init(bounds: CGRect, format: UIGraphicsImageRendererFormat) {
        super.init(bounds: bounds, format: format)
    }
    public override init(bounds: CGRect, format: UIGraphicsRendererFormat) {
        guard format is UIGraphicsImageRendererFormat else {
            nashiUnimplemented("UIGraphicsImageRenderer.init(bounds:format:) with another format class")
        }
        super.init(bounds: bounds, format: format)
    }

    internal override var nashiAllowsImageOutput: Bool { true }
    internal override class func nashiDefaultFormat() -> UIGraphicsRendererFormat { UIGraphicsImageRendererFormat.default() }
    // Memo U17: every rendering starts from a fresh bitmap.
    internal override var nashiReusesContext: Bool { false }
    internal override var nashiImageScale: CGFloat? {
        (format as? UIGraphicsImageRendererFormat).map { nashiGraphicsScale($0.scale) }
    }

    internal override class var nashiContextClass: AnyClass { UIGraphicsImageRendererContext.self }

    // Nil, so nothing is drawn, for an empty size or a scale that is not a
    // positive number (U5, U10, U45).
    internal override class func nashiMakeContext(_ format: UIGraphicsRendererFormat) -> CGContext? {
        guard let format = format as? UIGraphicsImageRendererFormat else {
            nashiUnimplemented("UIGraphicsImageRenderer.context(with:) with another format class")
        }
        let scale = nashiGraphicsScale(format.scale), size = format.bounds.size
        guard scale > 0, scale.isFinite, size.width > 0, size.height > 0 else { return nil }
        let range: CGContext.RendererRange
        // U30: unspecified renders as automatic does.
        switch format.preferredRange {
        case .unspecified, .automatic: range = .deferred
        case .extended: range = .extended
        case .standard: range = .standard
        default: nashiUnimplemented("UIGraphicsImageRendererFormat.preferredRange")
        }
        guard let width = nashiPixelCount(size.width, scale), let height = nashiPixelCount(size.height, scale),
              let context = CGContext.nashiRendererContext(width: width, height: height,
                                                           opaque: format.opaque, range: range) else {
            nashiUnimplemented("UIGraphicsImageRenderer.context(with:) bitmap")
        }
        nashiEnableHierarchyCompositing(context)
        return context
    }

    // Top-left origin, points, and the bounds' origin (U8, U9, U11).
    internal override class func nashiPrepare(_ context: CGContext, _ rendererContext: UIGraphicsRendererContext) {
        guard let format = rendererContext.format as? UIGraphicsImageRendererFormat else {
            nashiUnimplemented("UIGraphicsImageRenderer.prepare(_:with:) with another format class")
        }
        let scale = nashiGraphicsScale(format.scale), bounds = format.bounds
        context.translateBy(x: 0, y: (bounds.size.height * scale).rounded(.up))
        context.scaleBy(x: scale, y: -scale)
        context.translateBy(x: -bounds.origin.x, y: -bounds.origin.y)
    }

    open func image(actions: (UIGraphicsImageRendererContext) -> Void) -> UIImage {
        let context = nashiRun({ context in
            guard let context = context as? UIGraphicsImageRendererContext else {
                nashiUnimplemented("UIGraphicsImageRenderer.image(actions:) with another context class")
            }
            actions(context)
        })
        // U5, U10, U45: without a bitmap the image is empty, of scale 1.
        return (context as? UIGraphicsImageRendererContext)?.currentImage ?? UIImage()
    }
    open func pngData(actions: (UIGraphicsImageRendererContext) -> Void) -> Data {
        image(actions: actions).pngData() ?? Data()
    }
    open func jpegData(withCompressionQuality compressionQuality: CGFloat,
                       actions: (UIGraphicsImageRendererContext) -> Void) -> Data {
        image(actions: actions).jpegData(compressionQuality: compressionQuality) ?? Data()
    }
}
