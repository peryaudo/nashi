// SPDX-License-Identifier: Apache-2.0

// Model geometry and tree behavior: docs/spec/QuartzCore/CALayer.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

// What a view does for the layer that backs it (docs/spec/UIKit/DrawRect.md).
package protocol NashiLayerViewDrawing: AnyObject {
    var nashiDrawsContent: Bool { get }
    var nashiIsPlainView: Bool { get }
    /// Draws the view's content into its layer; true when the layer stays marked.
    func nashiDisplay(_ layer: CALayer) -> Bool
    func nashiLayerNeedsDisplay()
    func nashiLayerNeedsLayout()
    var nashiViewNeedsLayout: Bool { get }
    func nashiLayoutSublayers()
}

@objc(CALayer)
open class CALayer: NSObject, NSSecureCoding {
    public override init() { super.init() }
    public required init?(coder: NSCoder) { nashiUnimplemented("CALayer.init(coder:)") }
    open func encode(with coder: NSCoder) { nashiUnimplemented("CALayer.encode(with:)") }
    open class var supportsSecureCoding: Bool { nashiUnimplemented("CALayer.supportsSecureCoding") }

    open var position = CGPoint.zero {
        didSet {
            precondition(!position.x.isNaN && !position.y.isNaN)
            modelChanged(unless: position == oldValue)
        }
    }
    open var bounds = CGRect.zero {
        didSet {
            bounds = Self.standardize(bounds)
            modelChanged(unless: bounds == oldValue)
            if bounds.size != oldValue.size { markChangedLayout() }
            // DrawRect Q18.
            if needsDisplayOnBoundsChange && bounds != oldValue { setNeedsDisplay() }
        }
    }
    open var anchorPoint = CGPoint(x: 0.5, y: 0.5) { didSet { modelChanged(unless: anchorPoint == oldValue) } }
    open var anchorPointZ: CGFloat = 0 { didSet { modelChanged(unless: anchorPointZ == oldValue) } }
    open var zPosition: CGFloat = 0 {
        didSet {
            let limit = CGFloat(Float.greatestFiniteMagnitude)
            if zPosition > limit { zPosition = limit }
            if zPosition < -limit { zPosition = -limit }
            modelChanged(unless: zPosition == oldValue)
        }
    }
    open var transform = CATransform3DIdentity { didSet { modelChanged(unless: CATransform3DEqualToTransform(transform, oldValue)) } }
    open var sublayerTransform = CATransform3DIdentity { didSet { modelChanged(unless: CATransform3DEqualToTransform(sublayerTransform, oldValue)) } }
    open var cornerRadius: CGFloat = 0 { didSet { modelChanged(unless: cornerRadius == oldValue) } }
    open var opacity: Float = 1 { didSet { modelChanged(unless: opacity == oldValue) } }
    open var isHidden = false { didSet { modelChanged(unless: isHidden == oldValue) } }
    open var masksToBounds = false { didSet { modelChanged(unless: masksToBounds == oldValue) } }
    // Drawing that is no layer value: the black laid over the superlayer behind this layer,
    // and the outlines that cut this layer and its sublayers within the corner rectangles.
    // The screen's cut shows only in a picture of the screen.
    package var nashiBackdropAlpha: CGFloat = 0
    package var nashiSheetLook = NashiSheetLook()
    package var nashiCornerCut: ((CGRect) -> (outline: CGPath, corners: [CGRect]))?
    package var nashiScreenCornerCut: ((CGRect) -> (outline: CGPath, corners: [CGRect]))?
    // A shape on a bar's material casts a soft shadow and has a thin rim (MaterialEdge.swift).
    var nashiHasMaterialEdge = false
    open var backgroundColor: CGColor? { didSet { modelChanged(unless: backgroundColor == oldValue) } }
    open var borderWidth: CGFloat = 0 { didSet { modelChanged(unless: borderWidth == oldValue) } }
    open var borderColor: CGColor? = CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1) { didSet { modelChanged(unless: borderColor == oldValue) } }

    // A change of the tree belongs to a transaction, an unchanged value does not
    // (property_change_holds_later_commit, same_value_change_before_commit).
    private func modelChanged(unless unchanged: Bool = false) {
        if !unchanged { CATransaction.nashiLayerChanged() }
    }

    private static func standardize(_ rect: CGRect) -> CGRect {
        let x = rect.origin.x, y = rect.origin.y
        let w = rect.size.width, h = rect.size.height
        precondition(!x.isNaN && !y.isNaN && !w.isNaN && !h.isNaN)
        return CGRect(x: w < 0 ? x + w : x, y: h < 0 ? y + h : y,
                      width: abs(w), height: abs(h))
    }

    private var anchorOffset: CGPoint {
        CGPoint(x: anchorPoint.x * bounds.size.width, y: anchorPoint.y * bounds.size.height)
    }
    private var anchor: CGPoint {
        CGPoint(x: bounds.origin.x + anchorOffset.x, y: bounds.origin.y + anchorOffset.y)
    }

    open var frame: CGRect {
        get {
            let offset = anchorOffset
            if CATransform3DIsIdentity(transform) {
                return CGRect(x: position.x - offset.x, y: position.y - offset.y,
                              width: bounds.size.width, height: bounds.size.height)
            }
            let rect = CGRect(x: -offset.x, y: -offset.y, width: bounds.size.width, height: bounds.size.height)
            let matrix = CATransform3DTranslate(transform, 0, 0, -anchorPointZ)
            let projected = Self.mapRect(rect) { Self.project($0, matrix) }
            if projected.isInfinite { return projected }
            return CGRect(x: projected.origin.x + position.x, y: projected.origin.y + position.y,
                          width: projected.size.width, height: projected.size.height)
        }
        set {
            let rect = Self.standardize(newValue)
            let affine = affineTransform()
            position = CGPoint(x: rect.origin.x + anchorPoint.x * rect.size.width - affine.tx,
                               y: rect.origin.y + anchorPoint.y * rect.size.height - affine.ty)
            let size = rect.size.applying(affine.inverted())
            bounds = CGRect(origin: bounds.origin, size: CGSize(width: abs(size.width), height: abs(size.height)))
        }
    }

    open func affineTransform() -> CGAffineTransform {
        CATransform3DIsAffine(transform) ? CATransform3DGetAffineTransform(transform) : .identity
    }
    open func setAffineTransform(_ m: CGAffineTransform) { transform = CATransform3DMakeAffineTransform(m) }

    // The backing view is retained by the layer's parent while attached.
    package weak var backingView: AnyObject?
    private var retainedViews: [ObjectIdentifier: AnyObject] = [:]
    private func retainView(of layer: CALayer) {
        retainedViews[ObjectIdentifier(layer)] = layer.backingView
    }

    private var children: [CALayer] = []
    private weak var parent: CALayer?
    open var superlayer: CALayer? { parent }
    open var sublayers: [CALayer]? {
        get { children.isEmpty ? nil : children }
        set {
            let next = newValue ?? []
            for child in next { validateInsertion(child) }
            let previous = children
            if !next.elementsEqual(previous, by: ===) { markChangedLayout() }
            let nextViews = next.compactMap { $0.backingView }
            for child in previous where child.parent === self { child.parent = nil }
            children = []
            for child in next {
                if child.parent !== self { child.detachFromParent() }
                child.parent = self
            }
            let previousViews = retainedViews
            children = next
            retainedViews = [:]
            for child in next { retainView(of: child) }
            if !next.isEmpty { CATransaction.nashiRetainUntilCommit([self] + next) }
            withExtendedLifetime((previous, previousViews, nextViews)) {}
        }
    }
    private func validateInsertion(_ layer: CALayer) {
        var ancestor: CALayer? = self
        while let current = ancestor {
            precondition(current !== layer, "Layer hierarchy must be acyclic")
            ancestor = current.parent
        }
    }
    private func index(of layer: CALayer) -> Int? { children.firstIndex { $0 === layer } }
    private func insert(_ layer: CALayer, at index: Int) {
        validateInsertion(layer)
        var destination = min(index, children.count)
        if layer.parent === self, let old = self.index(of: layer), old < destination { destination -= 1 }
        let view = layer.backingView
        layer.detachFromParent()
        children.insert(layer, at: destination)
        layer.parent = self
        retainedViews[ObjectIdentifier(layer)] = view
        markChangedLayout()
        CATransaction.nashiRetainUntilCommit([self, layer])
    }
    open func addSublayer(_ layer: CALayer) { insert(layer, at: children.count) }
    open func insertSublayer(_ layer: CALayer, at idx: UInt32) { insert(layer, at: Int(idx)) }
    open func insertSublayer(_ layer: CALayer, above sibling: CALayer?) {
        insert(layer, at: sibling.flatMap { index(of: $0) }.map { $0 + 1 } ?? children.count)
    }
    open func insertSublayer(_ layer: CALayer, below sibling: CALayer?) {
        insert(layer, at: sibling.map { index(of: $0) ?? children.count } ?? 0)
    }
    open func removeFromSuperlayer() { detachFromParent() }

    private func detachFromParent() {
        let previous = parent
        parent = nil
        if let previous, let index = previous.index(of: self) {
            previous.children.remove(at: index)
            previous.retainedViews.removeValue(forKey: ObjectIdentifier(self))
            previous.markChangedLayout()
            modelChanged()
        }
    }
    open func replaceSublayer(_ oldLayer: CALayer, with newLayer: CALayer) {
        precondition(index(of: oldLayer) != nil, "Old layer must be a child")
        guard oldLayer !== newLayer else { return }
        validateInsertion(newLayer)
        let view = newLayer.backingView
        newLayer.detachFromParent()
        let index = index(of: oldLayer)!
        children[index] = newLayer
        oldLayer.parent = nil
        newLayer.parent = self
        retainedViews[ObjectIdentifier(newLayer)] = view
        retainedViews.removeValue(forKey: ObjectIdentifier(oldLayer))
        markChangedLayout()
        CATransaction.nashiRetainUntilCommit([self, newLayer])
    }

    // Each edge projects onto the parent plane before proceeding to the next edge.
    private var parentMap: CATransform3D {
        let a = anchor
        var map = CATransform3DTranslate(transform, -a.x, -a.y, -anchorPointZ)
        // An affine translation retains its linear part even with an infinite position.
        if CATransform3DIsAffine(map), (!position.x.isFinite || !position.y.isFinite),
           parent == nil || CATransform3DIsIdentity(parent!.sublayerTransform) {
            map.m41 += position.x
            map.m42 += position.y
            map.m43 += zPosition
            return map
        }
        map = CATransform3DConcat(map, CATransform3DMakeTranslation(position.x, position.y, zPosition))
        if let parent {
            let pivot = parent.anchor
            map = CATransform3DConcat(map, CATransform3DMakeTranslation(-pivot.x, -pivot.y, -parent.anchorPointZ))
            map = CATransform3DConcat(map, parent.sublayerTransform)
            map = CATransform3DConcat(map, CATransform3DMakeTranslation(pivot.x, pivot.y, parent.anchorPointZ))
        }
        return map
    }
    private static func project(_ p: CGPoint, _ t: CATransform3D) -> CGPoint {
        let w = CATransform3DIsAffine(t) ? 1 : max(p.x * t.m14 + p.y * t.m24 + t.m44, 0)
        return CGPoint(x: (p.x * t.m11 + p.y * t.m21 + t.m41) / w,
                       y: (p.x * t.m12 + p.y * t.m22 + t.m42) / w)
    }
    private static func unproject(_ p: CGPoint, _ t: CATransform3D) -> CGPoint {
        let a = t.m11 - p.x * t.m14, b = t.m21 - p.x * t.m24
        let c = t.m12 - p.y * t.m14, d = t.m22 - p.y * t.m24
        let x = p.x * t.m44 - t.m41, y = p.y * t.m44 - t.m42
        let determinant = a * d - b * c
        let nx = x * d - b * y, ny = a * y - x * c
        let isAffine = CATransform3DIsAffine(t)
        let homogeneousDeterminant = isAffine ? t.m11 * t.m22 - t.m21 * t.m12
            : t.m11 * (t.m22 * t.m44 - t.m24 * t.m42)
                - t.m21 * (t.m12 * t.m44 - t.m14 * t.m42)
                + t.m41 * (t.m12 * t.m24 - t.m14 * t.m22)
        let inverse = isAffine ? nil : inverseSpatialTransform(t)
        let spatiallySingular = isAffine
            ? homogeneousDeterminant == 0 : inverse == nil
        if spatiallySingular || t.m14 != 0 || t.m24 != 0 || t.m34 != 0 || t.m44 != 1 {
            // Intersect the inverse-transformed ray with the destination plane.
            // A singular spatial inverse falls back to the forward matrix.
            let ray = inverse ?? t
            let z = -(p.x * ray.m13 + p.y * ray.m23 + ray.m43) / ray.m33
            let w = max((p.x * ray.m14 + p.y * ray.m24 + ray.m44).addingProduct(z, ray.m34), 0)
            return CGPoint(x: (p.x * ray.m11 + p.y * ray.m21 + ray.m41).addingProduct(z, ray.m31) / w,
                           y: (p.x * ray.m12 + p.y * ray.m22 + ray.m42).addingProduct(z, ray.m32) / w)
        }
        if homogeneousDeterminant == 0 {
            if t.m14 == 0 && t.m24 == 0 && t.m44 == 0 {
                return CGPoint(x: CGFloat.nan, y: CGFloat.nan)
            }
            return CGPoint(x: nx / determinant, y: ny / determinant)
        }
        let w = max(determinant / homogeneousDeterminant, 0)
        return CGPoint(x: (nx / homogeneousDeterminant) / w,
                       y: (ny / homogeneousDeterminant) / w)
    }
    private static func mapRect(_ rect: CGRect, _ map: (CGPoint) -> CGPoint) -> CGRect {
        if rect.isNull || rect.isInfinite { return rect }
        let corners = [CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                       CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY)].map(map)
        if corners.contains(where: { !$0.x.isFinite || !$0.y.isFinite }) { return .infinite }
        let xs = corners.map { $0.x }, ys = corners.map { $0.y }
        return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
    }
    private var ancestry: [CALayer] {
        var layers: [CALayer] = [self]
        while let parent = layers.last?.parent { layers.append(parent) }
        return layers
    }
    private static func conversionPaths(_ source: CALayer?, _ destination: CALayer?) -> ([CALayer], [CALayer]) {
        var outward = source?.ancestry ?? [], inward = destination?.ancestry ?? []
        while let a = outward.last, let b = inward.last, a === b {
            outward.removeLast()
            inward.removeLast()
        }
        return (outward, inward.reversed())
    }
    private static func requireUnflipped(_ layers: [CALayer]) {
        if layers.contains(where: { $0.parent?.isGeometryFlipped == true }) {
            nashiUnimplemented("CALayer.isGeometryFlipped")
        }
    }
    open func convert(_ p: CGPoint, to l: CALayer?) -> CGPoint {
        let (outward, inward) = Self.conversionPaths(self, l)
        Self.requireUnflipped(outward + inward)
        let rootPoint = outward.reduce(p) { Self.project($0, $1.parentMap) }
        return inward.reduce(rootPoint) { Self.unproject($0, $1.parentMap) }
    }
    open func convert(_ p: CGPoint, from l: CALayer?) -> CGPoint {
        let (outward, inward) = Self.conversionPaths(l, self)
        Self.requireUnflipped(outward + inward)
        let rootPoint = outward.reduce(p) { Self.project($0, $1.parentMap) }
        return inward.reduce(rootPoint) { Self.unproject($0, $1.parentMap) }
    }
    open func convert(_ r: CGRect, to l: CALayer?) -> CGRect { Self.mapRect(r) { convert($0, to: l) } }
    open func convert(_ r: CGRect, from l: CALayer?) -> CGRect { Self.mapRect(r) { convert($0, from: l) } }

    // Declarations recorded by the compile probes. Their runtime behavior awaits its spec memo.
    public init(layer: Any) { nashiUnimplemented("CALayer.init(layer:)") }
    public init(remoteClientId client_id: UInt32) { nashiUnimplemented("CALayer.init(remoteClientId:)") }
    open func presentation() -> Self? { nashiUnimplemented("CALayer.presentation()") }
    open func model() -> Self { nashiUnimplemented("CALayer.model()") }
    // LayerContents U1–U4 and UIImageView Q10–Q18.
    open var contents: Any? {
        get {
            if let make = contentsMaker {
                contentsMaker = nil
                madeContents = make()
            }
            return madeContents
        }
        set {
            let unchanged = contentsMaker == nil && newValue as AnyObject? === madeContents as AnyObject?
            (contentsMaker, madeContents) = (nil, newValue)
            modelChanged(unless: unchanged)
        }
    }
    private var madeContents: Any?
    private var contentsMaker: (() -> CGImage?)?
    /// Whether the layer has contents, which asking does not make.
    package var nashiHasContents: Bool { contentsMaker != nil || madeContents != nil }
    /// Sets contents that are made when first read: a picture that no reader asks for costs nothing.
    package func nashiSetContents(madeBy make: @escaping () -> CGImage?) {
        (contentsMaker, madeContents) = (make, nil)
        modelChanged()
    }
    open var contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1) { didSet { modelChanged(unless: contentsRect == oldValue) } }
    open var contentsCenter = CGRect(x: 0, y: 0, width: 1, height: 1) { didSet { modelChanged(unless: contentsCenter == oldValue) } }
    open var contentsGravity: CALayerContentsGravity = .resize {
        didSet {
            if !CALayerContentsGravity.values.contains(contentsGravity) { contentsGravity = .center }
            modelChanged(unless: contentsGravity == oldValue)
        }
    }
    package var contentsOrientation = CGAffineTransform.identity
    package var contentsSwapsAxes = false
    package var contentsTint: (() -> CGColor)?
    package var contentsCapInsets = CGRect.zero
    package var contentsCapCenter: CGRect?
    package var displaysAssignedContents = false
    private var displayPending = false
    private var displaying = false
    // A view's drawn contents hold its background color; rendering has used them
    // once `nashiContentsShown` is set (DrawRect Q35, Q37).
    package var nashiContentsIncludeBackground = false
    package var nashiContentsShown = false
    open func display() {
        // UIImageView Q40: display leaves the selected image in contents.
        if displaysAssignedContents {
            displayPending = false
            return
        }
        if let view = backingView as? NashiLayerViewDrawing {
            if view.nashiDrawsContent {
                guard !displaying else { return }
                displaying = true
                // A mark made while drawing is dropped (DrawRect Q15).
                let marked = view.nashiDisplay(self)
                displaying = false
                displayPending = marked
                return
            }
            // A plain view without drawing leaves contents alone (DrawRect Q12).
            if view.nashiIsPlainView && type(of: self) == CALayer.self {
                displayPending = false
                return
            }
        }
        // What a framework view's own layer keeps in contents is not observed.
        guard backingView == nil || type(of: self) != CALayer.self else { nashiUnimplemented("CALayer.display()") }
        // Nor is the orientation of the drawing context below flipped geometry.
        if ancestry.contains(where: { $0.isGeometryFlipped }) {
            nashiUnimplemented("CALayer.isGeometryFlipped")
        }
        displayPending = false
        drawBackingStore()
    }
    // The default draws nothing: https://developer.apple.com/documentation/quartzcore/calayer/draw(in:)
    open func draw(in ctx: CGContext) {}

    // LayerContents U33: the drawn pixels become contents; an opaque layer has no alpha.
    // A fraction of a pixel takes a whole one, as for a view's drawing; an empty
    // layer has nothing to draw, and a commit must get past it.
    private func drawBackingStore() {
        if bounds.width == 0 || bounds.height == 0 {
            contents = nil
            return
        }
        let width = (bounds.width * contentsScale).rounded(.up), height = (bounds.height * contentsScale).rounded(.up)
        guard contentsScale > 0, width <= 16_384, height <= 16_384,
              bounds.minX.isFinite, bounds.minY.isFinite,
              let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: (isOpaque ? CGImageAlphaInfo.noneSkipLast : .premultipliedLast).rawValue)
        else { nashiUnimplemented("CALayer.display()") }
        context.hasOwnedBaseSpace = true
        if backingView != nil { context.nashiViewScale = contentsScale }
        // Layer coordinates start at the first row of the image.
        context.translateBy(x: 0, y: height)
        context.scaleBy(x: contentsScale, y: -contentsScale)
        context.translateBy(x: -bounds.minX, y: -bounds.minY)
        draw(in: context)
        // A standalone layer keeps even a blank image; a view's layer that drew nothing
        // keeps none (marked_base_class_layer_flush, view_drawing_layer_class_flush).
        if backingView != nil, let data = context.data,
           UnsafeRawBufferPointer(start: data, count: context.bytesPerRow * context.height).allSatisfy({ $0 == 0 }) {
            contents = nil
            return
        }
        guard let image = context.makeImage() else { nashiUnimplemented("CALayer.display()") }
        contents = image
    }
    open var mask: CALayer? {
        get { nashiUnimplemented("CALayer.mask") }
        set { nashiUnimplemented("CALayer.mask") }
    }
    open var isDoubleSided: Bool {
        get { nashiUnimplemented("CALayer.isDoubleSided") }
        set { nashiUnimplemented("CALayer.isDoubleSided") }
    }
    open var shadowOpacity: Float {
        get { nashiUnimplemented("CALayer.shadowOpacity") }
        set { nashiUnimplemented("CALayer.shadowOpacity") }
    }
    open var shadowRadius: CGFloat {
        get { nashiUnimplemented("CALayer.shadowRadius") }
        set { nashiUnimplemented("CALayer.shadowRadius") }
    }
    open var shadowOffset: CGSize {
        get { nashiUnimplemented("CALayer.shadowOffset") }
        set { nashiUnimplemented("CALayer.shadowOffset") }
    }
    open var shadowColor: CGColor? {
        get { nashiUnimplemented("CALayer.shadowColor") }
        set { nashiUnimplemented("CALayer.shadowColor") }
    }
    open var shadowPath: CGPath? {
        get { nashiUnimplemented("CALayer.shadowPath") }
        set { nashiUnimplemented("CALayer.shadowPath") }
    }
    open var style: [AnyHashable : Any]? {
        get { nashiUnimplemented("CALayer.style") }
        set { nashiUnimplemented("CALayer.style") }
    }
    open var allowsEdgeAntialiasing: Bool {
        get { nashiUnimplemented("CALayer.allowsEdgeAntialiasing") }
        set { nashiUnimplemented("CALayer.allowsEdgeAntialiasing") }
    }
    open var allowsGroupOpacity: Bool {
        get { nashiUnimplemented("CALayer.allowsGroupOpacity") }
        set { nashiUnimplemented("CALayer.allowsGroupOpacity") }
    }
    open var filters: [Any]? {
        get { nashiUnimplemented("CALayer.filters") }
        set { nashiUnimplemented("CALayer.filters") }
    }
    open var compositingFilter: Any? {
        get { nashiUnimplemented("CALayer.compositingFilter") }
        set { nashiUnimplemented("CALayer.compositingFilter") }
    }
    open var backgroundFilters: [Any]? {
        get { nashiUnimplemented("CALayer.backgroundFilters") }
        set { nashiUnimplemented("CALayer.backgroundFilters") }
    }
    // LayerContents U22 and U23: render(in:) takes neither filter from the layer.
    open var magnificationFilter = CALayerContentsFilter.linear { didSet { modelChanged(unless: magnificationFilter == oldValue) } }
    open var minificationFilter = CALayerContentsFilter.linear { didSet { modelChanged(unless: minificationFilter == oldValue) } }
    open var minificationFilterBias: Float = 0 { didSet { modelChanged(unless: minificationFilterBias == oldValue) } }
    // LayerContents D16 and isOpaque_storage.
    open var isOpaque: Bool = false { didSet { modelChanged(unless: isOpaque == oldValue) } }
    // LayerContents U7: each flipped layer from this one to the root turns it over.
    open func contentsAreFlipped() -> Bool {
        ancestry.filter { $0.isGeometryFlipped }.count.isMultiple(of: 2)
    }
    open var isGeometryFlipped = false { didSet { modelChanged(unless: isGeometryFlipped == oldValue) } }
    open var drawsAsynchronously: Bool {
        get { nashiUnimplemented("CALayer.drawsAsynchronously") }
        set { nashiUnimplemented("CALayer.drawsAsynchronously") }
    }
    open var shouldRasterize: Bool {
        get { nashiUnimplemented("CALayer.shouldRasterize") }
        set { nashiUnimplemented("CALayer.shouldRasterize") }
    }
    open var rasterizationScale: CGFloat {
        get { nashiUnimplemented("CALayer.rasterizationScale") }
        set { nashiUnimplemented("CALayer.rasterizationScale") }
    }
    open var contentsScale: CGFloat = 1 { didSet { modelChanged(unless: contentsScale == oldValue) } }
    open func setNeedsDisplay() {
        displayPending = true
        CATransaction.nashiNeedsCommit()
        (backingView as? NashiLayerViewDrawing)?.nashiLayerNeedsDisplay()
    }
    // A view's layer redraws whole whatever the rectangle (DrawRect Q24–Q28).
    open func setNeedsDisplay(_ r: CGRect) { setNeedsDisplay() }
    open var needsDisplayOnBoundsChange = false { didSet { modelChanged(unless: needsDisplayOnBoundsChange == oldValue) } }
    open func displayIfNeeded() { if displayPending && !displaying { display() } }
    open func needsDisplay() -> Bool { displayPending }
    open class func needsDisplay(forKey key: String) -> Bool { nashiUnimplemented("CALayer.needsDisplay(forKey:)") }
    open func removeAllAnimations() { nashiUnimplemented("CALayer.removeAllAnimations()") }
    open func removeAnimation(forKey key: String) { nashiUnimplemented("CALayer.removeAnimation(forKey:)") }
    open func animationKeys() -> [String]? { nashiUnimplemented("CALayer.animationKeys()") }
    private var layoutPending = false
    open func setNeedsLayout() { markLayout() }
    // A change of size or of the sublayers marks a layer, a move does not
    // (plain_layer_*_then_flush, view_layer_sublayer_change_layout). The mark of a
    // view's layer is the view's, and passes no overridable method.
    private func markLayout() {
        if let view = backingView as? NashiLayerViewDrawing {
            view.nashiLayerNeedsLayout()
        } else {
            layoutPending = true
            CATransaction.nashiNeedsCommit()
        }
    }
    // A layout that resizes its layer or changes its sublayers does not ask for
    // another (layout_resizing_own_bounds_repeat, layout_adding_own_sublayer_repeat).
    private func markChangedLayout() {
        if !nashiIsLayingOut { markLayout() }
    }
    // The default asks the delegate, which for a backing layer is the view
    // (backing_layer_layoutSublayers_override).
    open func layoutSublayers() { (backingView as? NashiLayerViewDrawing)?.nashiLayoutSublayers() }
    /// The layout and the display a commit gives a layer of a shown window.
    package func nashiCommitLayout() {
        guard layoutPending else { return }
        layoutPending = false
        nashiLayOut()
    }
    package private(set) var nashiIsLayingOut = false
    package func nashiLayOut() {
        let outer = nashiIsLayingOut
        nashiIsLayingOut = true
        layoutSublayers()
        nashiIsLayingOut = outer
    }
    package func nashiCommitDisplay() {
        displayPending = false
        display()
    }
    open func layoutIfNeeded() { nashiUnimplemented("CALayer.layoutIfNeeded()") }
    open func needsLayout() -> Bool { nashiNeedsLayout }
    /// The mark itself, which no override changes.
    package var nashiNeedsLayout: Bool {
        (backingView as? NashiLayerViewDrawing)?.nashiViewNeedsLayout ?? layoutPending
    }
    open func preferredFrameSize() -> CGSize { nashiUnimplemented("CALayer.preferredFrameSize()") }
    open func convertTime(_ t: Double, from l: CALayer?) -> Double { nashiUnimplemented("CALayer.convertTime(_:from:)") }
    open func convertTime(_ t: Double, to l: CALayer?) -> Double { nashiUnimplemented("CALayer.convertTime(_:to:)") }
    open func hitTest(_ p: CGPoint) -> CALayer? { nashiUnimplemented("CALayer.hitTest(_:)") }
    open func contains(_ p: CGPoint) -> Bool { nashiUnimplemented("CALayer.contains(_:)") }
    open var visibleRect: CGRect { nashiUnimplemented("CALayer.visibleRect") }
    open func scroll(_ p: CGPoint) { nashiUnimplemented("CALayer.scroll(_:)") }
    open func scrollRectToVisible(_ r: CGRect) { nashiUnimplemented("CALayer.scrollRectToVisible(_:)") }
    open var name: String? {
        get { nashiUnimplemented("CALayer.name") }
        set { nashiUnimplemented("CALayer.name") }
    }
    open func shouldArchiveValue(forKey key: String) -> Bool { nashiUnimplemented("CALayer.shouldArchiveValue(forKey:)") }
    open class func defaultValue(forKey key: String) -> Any? { nashiUnimplemented("CALayer.defaultValue(forKey:)") }
    open var preferredDynamicRange: CALayer.DynamicRange {
        get { nashiUnimplemented("CALayer.preferredDynamicRange") }
        set { nashiUnimplemented("CALayer.preferredDynamicRange") }
    }
    open var contentsHeadroom: CGFloat {
        get { nashiUnimplemented("CALayer.contentsHeadroom") }
        set { nashiUnimplemented("CALayer.contentsHeadroom") }
    }
    open var wantsExtendedDynamicRangeContent: Bool {
        get { nashiUnimplemented("CALayer.wantsExtendedDynamicRangeContent") }
        set { nashiUnimplemented("CALayer.wantsExtendedDynamicRangeContent") }
    }
    open var toneMapMode: CALayer.ToneMapMode {
        get { nashiUnimplemented("CALayer.toneMapMode") }
        set { nashiUnimplemented("CALayer.toneMapMode") }
    }

    public struct DynamicRange: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static var automatic: DynamicRange { nashiUnimplemented("CALayer.DynamicRange.automatic") }
        public static var standard: DynamicRange { nashiUnimplemented("CALayer.DynamicRange.standard") }
        public static var constrainedHigh: DynamicRange { nashiUnimplemented("CALayer.DynamicRange.constrainedHigh") }
        public static var high: DynamicRange { nashiUnimplemented("CALayer.DynamicRange.high") }
    }

    public struct ToneMapMode: RawRepresentable, Hashable, Sendable {
        public let rawValue: String
        public init(rawValue: String) { self.rawValue = rawValue }
        public static var automatic: ToneMapMode { nashiUnimplemented("CALayer.ToneMapMode.automatic") }
        public static var never: ToneMapMode { nashiUnimplemented("CALayer.ToneMapMode.never") }
        public static var ifSupported: ToneMapMode { nashiUnimplemented("CALayer.ToneMapMode.ifSupported") }
    }

    open func render(in ctx: CGContext) {
        // A sublayer rendered alone below flipped geometry is not observed.
        if ancestry.dropFirst().contains(where: { $0.isGeometryFlipped }) {
            nashiUnimplemented("CALayer.isGeometryFlipped")
        }
        renderSubtree(in: ctx)
    }

    private func renderContents(in ctx: CGContext) {
        guard var image = contents as? CGImage,
              bounds.width.isFinite, bounds.height.isFinite, !bounds.isEmpty else { return }
        let unit = CGRect(x: 0, y: 0, width: 1, height: 1)
        // LayerContents U13, U14, U17: empty crop or zero scale is clear;
        // negative crop dimensions standardize, and a negative scale uses natural size.
        guard contentsScale.isFinite else { nashiUnimplemented("CALayer.render(in:)") }
        if contentsRect.isEmpty || contentsScale == 0 { return }
        let caps = contentsCapInsets
        // An image view's caps come with their own center; otherwise the layer's
        // crop and center rectangles choose the parts.
        let crop = contentsRect.standardized
        let parts = caps == .zero && (crop != unit || contentsCenter != unit)
        guard parts || (crop == unit && contentsCenter == (contentsCapCenter ?? unit)),
              !parts || (contentsOrientation.isIdentity && !contentsSwapsAxes),
              [crop.minX, crop.minY, crop.width, crop.height].allSatisfy({ $0.isFinite })
        else { nashiUnimplemented("CALayer.render(in:)") }
        if let contentsTint { image = nashiTintedImage(image, color: contentsTint()) }
        let scale = contentsScale < 0 ? 1 : contentsScale
        var size = CGSize(width: crop.width * CGFloat(image.width) / scale,
                          height: crop.height * CGFloat(image.height) / scale)
        if contentsSwapsAxes { size = CGSize(width: size.height, height: size.width) }
        switch contentsGravity {
        case .resize: size = bounds.size
        case .resizeAspect, .resizeAspectFill:
            let x = bounds.width / size.width, y = bounds.height / size.height
            let scale = contentsGravity == .resizeAspect ? min(x, y) : max(x, y)
            size = CGSize(width: size.width * scale, height: size.height * scale)
        default: break
        }
        var x = bounds.midX - size.width / 2, y = bounds.midY - size.height / 2
        switch contentsGravity {
        case .left, .topLeft, .bottomLeft: x = bounds.minX
        case .right, .topRight, .bottomRight: x = bounds.maxX - size.width
        default: break
        }
        // LayerContents U4 and U7: the vertical names follow contentsAreFlipped().
        let flipped = contentsAreFlipped()
        switch contentsGravity {
        case .bottom, .bottomLeft, .bottomRight: y = flipped ? bounds.minY : bounds.maxY - size.height
        case .top, .topLeft, .topRight: y = flipped ? bounds.maxY - size.height : bounds.minY
        default: break
        }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.translateBy(x: x, y: y)
        ctx.scaleBy(x: size.width, y: size.height)
        ctx.concatenate(contentsOrientation)
        // CGContext images have row zero at maximum y; layer contents have it at minimum y (U4, U6).
        ctx.concatenate(CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: 1))
        if parts {
            // LayerContents D13: only a gravity that resizes divides the image.
            let resizes = [.resize, .resizeAspect, .resizeAspectFill].contains(contentsGravity)
            drawContentsParts(image, in: ctx, crop: crop, center: resizes ? contentsCenter : unit,
                              size: size, scale: scale)
        } else if caps == .zero {
            ctx.drawLayerImage(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        } else {
            guard !contentsSwapsAxes, contentsOrientation.isIdentity else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            // Compare full pixel extents, allowing for roundoff in the point
            // conversion and the length of the device transform's axes.
            func atLeast(_ available: CGFloat, _ required: CGFloat) -> Bool {
                guard available.isFinite, required.isFinite else { return false }
                return available >= required || required - available <= 8 * max(available.ulp, required.ulp)
            }
            let leadingX = caps.origin.x * scale, trailingX = caps.size.width * scale
            let leadingY = caps.origin.y * scale, trailingY = caps.size.height * scale
            let pixelWidth = CGFloat(image.width), pixelHeight = CGFloat(image.height)
            // Only nonoverlapping integer source caps are observed in Q17.
            // LayerContents U21 supplies the zero-center boundary rule.
            guard [leadingX, trailingX, leadingY, trailingY].allSatisfy({
                $0.isFinite && $0 >= 0 && $0 == $0.rounded()
            }), leadingX + trailingX <= pixelWidth, leadingY + trailingY <= pixelHeight else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            let transform = ctx.nashiDeviceTransform
            let deviceWidth = (transform.a * transform.a + transform.b * transform.b).squareRoot()
            let deviceHeight = (transform.c * transform.c + transform.d * transform.d).squareRoot()
            // UIImageView Q48: a tiled zero center at an outer edge leaves the
            // source unscaled at every size. An axis without caps repeats it.
            func isTiledEdge(_ leading: CGFloat, _ trailing: CGFloat, _ pixels: CGFloat, center: CGFloat) -> Bool {
                center == 0 && (leading == pixels && trailing == 0 || leading == 0 && trailing == pixels)
            }
            let edgeX = isTiledEdge(leadingX, trailingX, pixelWidth, center: contentsCenter.size.width)
            let edgeY = isTiledEdge(leadingY, trailingY, pixelHeight, center: contentsCenter.size.height)
            if (edgeX || edgeY) && (edgeX || leadingX == 0 && trailingX == 0) &&
                (edgeY || leadingY == 0 && trailingY == 0) {
                let width = size.width * scale, height = size.height * scale
                // No recording reduces a tiled image on the device.
                guard atLeast(deviceWidth, width), atLeast(deviceHeight, height) else {
                    nashiUnimplemented("CALayer.render(in:)")
                }
                func tiled(_ coordinate: CGFloat, _ leading: CGFloat, _ trailing: CGFloat,
                           pixels: CGFloat, extent: CGFloat) -> LayerImageAxisSample {
                    let position = coordinate * extent
                    let source: CGFloat
                    if leading == 0 && trailing == 0 {
                        source = position.truncatingRemainder(dividingBy: pixels)
                    } else if trailing == 0 {
                        source = min(position, pixels - 0.5)
                    } else {
                        source = 0.5 + max(0, position - max(0, extent - (pixels - 0.5)))
                    }
                    return LayerImageAxisSample(coordinate: source, offset: 0, count: Int(pixels), deviceScale: 1)
                }
                ctx.drawLayerImage(image, in: unit) { u, v in
                    (tiled(u, leadingX, trailingX, pixels: pixelWidth, extent: width),
                     tiled(v, leadingY, trailingY, pixels: pixelHeight, extent: height), false)
                }
                return
            }
            guard atLeast(size.width * scale, leadingX + trailingX),
                  atLeast(size.height * scale, leadingY + trailingY) else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            var sourceX = [0, leadingX, pixelWidth - trailingX, pixelWidth]
            var sourceY = [0, leadingY, pixelHeight - trailingY, pixelHeight]
            let zeroX = sourceX[1] == sourceX[2], zeroY = sourceY[1] == sourceY[2]
            // U21: a zero center selects a whole pixel centered on the boundary.
            // The adjoining cap intervals each contribute half a pixel. A cap
            // interval that would then start outside the image has no extent.
            // At an outer edge this path takes a stretched center only (Q48:
            // negative extent in contentsCenter).
            if zeroX {
                guard leadingX > 0 && trailingX > 0 || contentsCenter.size.width < 0 else {
                    nashiUnimplemented("CALayer.render(in:)")
                }
                sourceX[1] -= 0.5
                sourceX[2] += 0.5
            }
            if zeroY {
                guard leadingY > 0 && trailingY > 0 || contentsCenter.size.height < 0 else {
                    nashiUnimplemented("CALayer.render(in:)")
                }
                sourceY[1] -= 0.5
                sourceY[2] += 0.5
            }
            let left = max(0, sourceX[1]) / scale, right = max(0, pixelWidth - sourceX[2]) / scale
            let top = max(0, sourceY[1]) / scale, bottom = max(0, pixelHeight - sourceY[2]) / scale
            let destX = [0, left / size.width, 1 - right / size.width, 1]
            let destY = [0, top / size.height, 1 - bottom / size.height, 1]
            // UIImageView Q48: a stretched center that starts past the image (a
            // zero center at its trailing edge) draws nothing after the cap.
            let endX = contentsCenter.origin.x > 1 ? pixelWidth / scale / size.width : 1
            let endY = contentsCenter.origin.y > 1 ? pixelHeight / scale / size.height : 1
            // All parts share the image's outer coverage. The sampling interval
            // changes at each cap boundary, but coverage is applied only once.
            let zeroCenter = zeroX || zeroY
            if zeroCenter {
                func preservesSourceIntervals(_ source: [CGFloat], nominalExtent: CGFloat,
                                              deviceExtent: CGFloat) -> Bool {
                    let deviceRatio = deviceExtent / nominalExtent
                    let centerPixels = source[2] - source[1]
                    let capPixels = source[3] - centerPixels
                    // The required full extent includes the device-scaled caps
                    // and a center at least as wide as its source interval.
                    return atLeast(deviceRatio, 1) &&
                        atLeast(deviceExtent, capPixels * deviceRatio + centerPixels)
                }
                guard preservesSourceIntervals(sourceX, nominalExtent: size.width * scale,
                                              deviceExtent: deviceWidth),
                      preservesSourceIntervals(sourceY, nominalExtent: size.height * scale,
                                              deviceExtent: deviceHeight) else {
                    nashiUnimplemented("CALayer.render(in:)")
                }
            }
            func map(_ coordinate: CGFloat, source: [CGFloat], destination: [CGFloat],
                     nominalExtent: CGFloat, deviceExtent: CGFloat) -> (LayerImageAxisSample, Int) {
                var index = 0
                for part in 0..<3 where destination[part + 1] > destination[part] {
                    index = part
                    if coordinate < destination[part + 1] { break }
                }
                let length = destination[index + 1] - destination[index]
                let fraction = (coordinate - destination[index]) / length
                let sourceLength = source[index + 1] - source[index]
                if zeroCenter {
                    // The half-pixel intervals sample the original neighbors (U21).
                    return (LayerImageAxisSample(coordinate: source[index] + fraction * sourceLength,
                                                offset: 0, count: Int(source[3]), deviceScale: 1), index)
                }
                // Integer source intervals retain the filtering of their former crops.
                guard sourceLength > 0 else { nashiUnimplemented("CALayer.render(in:)") }
                let deviceRatio = deviceExtent / nominalExtent
                var deviceScale = deviceRatio
                if index == 1 {
                    let capPixels = source[1] + source[3] - source[2]
                    let required = capPixels * deviceRatio + sourceLength
                    // Compare the full extents before subtracting the caps, so
                    // cancellation cannot turn a natural-size band into a reduction.
                    deviceScale = atLeast(deviceExtent, required) && atLeast(required, deviceExtent)
                        ? 1 : (deviceExtent - capPixels * deviceRatio) / sourceLength
                } else if atLeast(deviceRatio, 1) && atLeast(1, deviceRatio) {
                    deviceScale = 1
                }
                let sample = LayerImageAxisSample(coordinate: fraction * sourceLength,
                                                  offset: Int(source[index]), count: Int(sourceLength),
                                                  deviceScale: deviceScale)
                return (sample, index)
            }
            if endX < 1 || endY < 1 { ctx.clip(to: CGRect(x: 0, y: 1 - endY, width: endX, height: endY)) }
            ctx.drawLayerImage(image, in: unit) { u, v in
                let (horizontal, column) = map(u, source: sourceX, destination: destX,
                                               nominalExtent: size.width * scale, deviceExtent: deviceWidth)
                let (vertical, row) = map(v, source: sourceY, destination: destY,
                                         nominalExtent: size.height * scale, deviceExtent: deviceHeight)
                let origin = CGPoint(x: destX[column], y: 1 - destY[row + 1]).applying(transform)
                let aligned = origin.x == origin.x.rounded() && origin.y == origin.y.rounded()
                return (horizontal, vertical, aligned)
            }
        }
    }

    // One axis of a cropped image divided by its center rectangle, in source
    // pixels relative to the crop and in destination fractions (U11, U12, U18-U21).
    private struct ContentsAxis {
        var source: [CGFloat]
        var destination: [CGFloat]
        let origin: CGFloat
        let limit: Int
        let deviceExtent: CGFloat

        init(origin: CGFloat, length: CGFloat, center: (CGFloat, CGFloat), divided: Bool,
             points: CGFloat, scale: CGFloat, limit: Int, deviceExtent: CGFloat) {
            self.origin = origin
            self.limit = limit
            self.deviceExtent = deviceExtent
            guard divided else {
                source = [0, length]
                destination = [0, 1]
                return
            }
            var low = center.0 * length, high = (center.0 + center.1) * length
            // U21: a zero extent counts as one source pixel around its place.
            if center.1 == 0 {
                low -= 0.5
                high += 0.5
            }
            var leading = max(0, low) / scale, trailing = max(0, length - high) / scale
            // U21: equal caps that do not fit meet at the midpoint.
            if leading + trailing > points {
                guard abs(leading - trailing) <= 1e-9 * max(leading, trailing) else {
                    nashiUnimplemented("CALayer.render(in:)")
                }
                let shrink = points / (leading + trailing)
                leading *= shrink
                trailing *= shrink
            }
            // A center outside the image leaves no cap on that side (U21).
            source = [min(0, low), low, high, max(length, high)]
            destination = [0, leading / points, 1 - trailing / points, 1]
        }

        func sample(_ coordinate: CGFloat, nearest: Bool) -> LayerImageAxisSample? {
            var index = 0
            for part in 0..<(destination.count - 1) where destination[part + 1] > destination[part] {
                index = part
                if coordinate < destination[part + 1] { break }
            }
            let fraction = (coordinate - destination[index]) / (destination[index + 1] - destination[index])
            let length = source[index + 1] - source[index]
            let position = origin + source[index] + fraction * length
            guard position >= 0, position <= CGFloat(limit) else { return nil }
            let ratio = (destination[index + 1] - destination[index]) * deviceExtent / length
            // The context refuses a reduction at `.none`, so it gets the true ratio.
            if nearest || !(ratio < 1 - 1e-9) {
                return LayerImageAxisSample(coordinate: position, offset: 0, count: limit,
                                            deviceScale: nearest ? ratio : max(1, ratio))
            }
            // A reduced part is filtered within its own whole pixels.
            let start = origin + source[index]
            guard start >= 0, start == start.rounded(), length == length.rounded(),
                  start + length <= CGFloat(limit) else { nashiUnimplemented("CALayer.render(in:)") }
            return LayerImageAxisSample(coordinate: fraction * length, offset: Int(start),
                                        count: Int(length), deviceScale: ratio)
        }
    }

    private func drawContentsParts(_ image: CGImage, in ctx: CGContext, crop: CGRect, center: CGRect,
                                   size: CGSize, scale: CGFloat) {
        let unit = CGRect(x: 0, y: 0, width: 1, height: 1)
        let values = [center.origin.x, center.origin.y, center.size.width, center.size.height]
        guard values.allSatisfy({ $0.isFinite }), center.size.width >= 0, center.size.height >= 0,
              size.width > 0, size.height > 0 else { nashiUnimplemented("CALayer.render(in:)") }
        let transform = ctx.nashiDeviceTransform
        let width = CGFloat(image.width), height = CGFloat(image.height)
        let horizontal = ContentsAxis(origin: crop.minX * width, length: crop.width * width,
            center: (center.origin.x, center.size.width), divided: center != unit, points: size.width,
            scale: scale, limit: image.width,
            deviceExtent: (transform.a * transform.a + transform.b * transform.b).squareRoot())
        let vertical = ContentsAxis(origin: crop.minY * height, length: crop.height * height,
            center: (center.origin.y, center.size.height), divided: center != unit, points: size.height,
            scale: scale, limit: image.height,
            deviceExtent: (transform.c * transform.c + transform.d * transform.d).squareRoot())
        let nearest = ctx.interpolationQuality == .none
        ctx.drawLayerImage(image, in: unit) { u, v in
            (horizontal.sample(u, nearest: nearest), vertical.sample(v, nearest: nearest), false)
        }
    }

    // LayerContents D3 and U26: the border lies inside the bounds, above the sublayers.
    private func renderBorder(in ctx: CGContext) {
        guard borderWidth > 0, let borderColor else { return }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.setFillColor(borderColor)
        ctx.beginPath()
        ctx.addRect(bounds)
        let inner = bounds.insetBy(dx: borderWidth, dy: borderWidth)
        if !inner.isNull { ctx.addRect(inner) }
        ctx.fillPath(using: .evenOdd)
    }

    fileprivate var nashiGaussianBlur: CGFloat = 0
    // A clip of the layer and its sublayers that no public property of the layer shows.
    var nashiClipPath: CGPath?
    var nashiClipEvenOdd = false
    var nashiClipAntialiased = true
    // Applied to the composed layer in order (LayerEffects.swift).
    var nashiEffects: [NashiLayerEffect] = []
    var nashiUnfaded = false
    fileprivate var nashiBlurOpaque = false

    private func renderBlur(in ctx: CGContext) {
        // EnvironmentTraits B7: a separable Gaussian in premultiplied sRGB.
        let sigma = nashiGaussianBlur * (nashiBlurOpaque ? 0.5 : 1)
        guard sigma.isFinite, sigma > 0, sigma <= 128,
              bounds.width <= 4096, bounds.height <= 4096, !bounds.isEmpty else {
            nashiUnimplemented("View.blur(radius:opaque:) raster extent")
        }
        let padding = Int(ceil(3 * sigma))
        let width = Int(ceil(bounds.width)) + 2 * padding
        let height = Int(ceil(bounds.height)) + 2 * padding
        guard let bitmap = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                     bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let bytes = bitmap.data?.assumingMemoryBound(to: UInt8.self) else {
            nashiUnimplemented("View.blur(radius:opaque:) bitmap")
        }
        bitmap.translateBy(x: CGFloat(padding) - bounds.minX, y: CGFloat(height - padding) + bounds.minY)
        bitmap.scaleBy(x: 1, y: -1)
        renderSubtree(in: bitmap, applyBlur: false)
        let weights = (-padding...padding).map { exp(-0.5 * pow(CGFloat($0) / sigma, 2)) }
        let total = weights.reduce(0, +)
        let kernel = weights.map { $0 / total }
        var temporary = [Float](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                for offset in max(-padding, -x)...min(padding, width - 1 - x) {
                    let weight = Float(kernel[offset + padding])
                    for channel in 0..<4 {
                        temporary[(y * width + x) * 4 + channel] += weight * Float(bytes[y * bitmap.bytesPerRow + (x + offset) * 4 + channel])
                    }
                }
            }
        }
        for y in 0..<height {
            for x in 0..<width {
                for channel in 0..<4 {
                    var value: Float = 0
                    for offset in max(-padding, -y)...min(padding, height - 1 - y) {
                        value += Float(kernel[offset + padding]) * temporary[((y + offset) * width + x) * 4 + channel]
                    }
                    bytes[y * bitmap.bytesPerRow + x * 4 + channel] = UInt8(clamping: Int(value.rounded()))
                }
            }
        }
        guard let image = bitmap.makeImage() else { nashiUnimplemented("View.blur(radius:opaque:) image") }
        ctx.saveGState()
        ctx.translateBy(x: bounds.minX - CGFloat(padding), y: bounds.minY - CGFloat(padding))
        ctx.translateBy(x: 0, y: CGFloat(height))
        ctx.scaleBy(x: 1, y: -1)
        // Resampling a blur computed at one pixel per point is not observed.
        let m = ctx.nashiDeviceTransform
        guard abs(m.a) == 1 && m.b == 0 && m.c == 0 && abs(m.d) == 1
                || m.a == 0 && abs(m.b) == 1 && abs(m.c) == 1 && m.d == 0,
              m.tx == m.tx.rounded(), m.ty == m.ty.rounded() else {
            nashiUnimplemented("View.blur(radius:opaque:) raster scale")
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        ctx.restoreGState()
    }

    private var contentsHoldBackground: Bool {
        guard nashiContentsIncludeBackground, let image = contents as? CGImage else { return false }
        return contentsGravity == .resize
            || CGSize(width: CGFloat(image.width) / contentsScale,
                      height: CGFloat(image.height) / contentsScale) == bounds.size
    }

    // SolidColorViews U1–U5: opacity fades the composed subtree.
    private func renderSubtree(in ctx: CGContext, applyBlur: Bool = true) {
        if !nashiEffects.isEmpty { return renderEffects(in: ctx) { self.renderSubtree(in: $0, applyBlur: applyBlur) } }
        if applyBlur && nashiGaussianBlur > 0 {
            renderBlur(in: ctx)
            return
        }
        guard !isHidden, opacity > 0 else { return }
        // Only the square-cornered border of finite width is drawn.
        guard borderWidth <= 0 || (borderWidth.isFinite && cornerRadius <= 0),
              CATransform3DIsIdentity(sublayerTransform) else {
            nashiUnimplemented("CALayer.render(in:)")
        }
        // DrawRect Q8: rendering draws a marked view first.
        if (backingView as? NashiLayerViewDrawing)?.nashiDrawsContent == true { displayIfNeeded() }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        if nashiBackdropAlpha > 0, let superlayer {
            ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: nashiBackdropAlpha))
            ctx.fill(superlayer.bounds.offsetBy(dx: bounds.minX - frame.minX, dy: bounds.minY - frame.minY))
        }
        let screenCut = ctx.nashiPicturesScreen ? nashiScreenCornerCut?(bounds) : nil
        let cuts = [nashiCornerCut?(bounds), screenCut].compactMap { $0 }
        renderSheetShadow(in: ctx)
        if !cuts.isEmpty { ctx.clip(to: bounds) }
        renderComposed(in: ctx, cutBy: cuts[...])
        renderSheetGrabber(in: ctx)
    }

    private func renderComposed(in ctx: CGContext, cutBy cuts: ArraySlice<(outline: CGPath, corners: [CGRect])>) {
        guard let cut = cuts.first else { return renderComposed(in: ctx) }
        ctx.drawCut(by: cut.outline, at: cut.corners) { renderComposed(in: ctx, cutBy: cuts.dropFirst()) }
    }

    private func renderComposed(in ctx: CGContext) {
        if masksToBounds && cornerRadius <= 0 { ctx.clip(to: bounds) }
        if let path = nashiClipPath {
            ctx.beginPath()
            ctx.addPath(path)
            ctx.setShouldAntialias(nashiClipAntialiased)
            ctx.clip(using: nashiClipEvenOdd ? .evenOdd : .winding)
            ctx.setShouldAntialias(true)
        }
        let translucent = opacity < 1 && !nashiUnfaded
        if translucent {
            ctx.setAlpha(CGFloat(opacity))
            ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        }
        // SolidColorViews U24: even negative finite radii beyond Float's
        // range draw a rectangular background. U21 excludes negative infinity.
        let finiteRenderingRadius = cornerRadius.isFinite
        if nashiHasMaterialEdge { renderMaterialShadow(in: ctx) }
        if finiteRenderingRadius, let backgroundColor, !contentsHoldBackground {
            ctx.setFillColor(backgroundColor)
            ctx.fillLayerBounds(bounds, radius: cornerRadius)
        }
        if masksToBounds && finiteRenderingRadius && cornerRadius > 0 {
            ctx.clipLayerBounds(bounds, radius: cornerRadius)
        }
        if nashiHasMaterialEdge { renderMaterialRim(in: ctx) }
        renderContents(in: ctx)
        if contents != nil { nashiContentsShown = true }
        for child in children {
            guard !child.isHidden, child.opacity > 0 else { continue }
            guard child.zPosition == 0, CATransform3DIsAffine(child.transform) else {
                nashiUnimplemented("CALayer.render(in:)")
            }
            ctx.saveGState()
            // LayerContents U7: flipped geometry mirrors the sublayers within the bounds.
            if isGeometryFlipped {
                ctx.translateBy(x: 0, y: bounds.minY + bounds.maxY)
                ctx.scaleBy(x: 1, y: -1)
            }
            ctx.translateBy(x: child.position.x, y: child.position.y)
            ctx.concatenate(child.affineTransform())
            ctx.translateBy(x: -child.anchor.x, y: -child.anchor.y)
            child.renderSubtree(in: ctx)
            ctx.restoreGState()
        }
        renderBorder(in: ctx)
        if translucent { ctx.endTransparencyLayer() }
    }
}

// Internal Swift ABI entry point for SwiftUI's list cards.
@_silgen_name("_NashiSetLayerClipPath")
@usableFromInline
internal func nashiSetLayerClipPath(_ layer: CALayer, _ path: CGPath) {
    layer.nashiClipPath = path
}

// Internal Swift ABI entry point for SwiftUI's blur groups.
@_silgen_name("_NashiSetLayerGaussianBlur")
@usableFromInline
internal func nashiSetLayerGaussianBlur(_ layer: CALayer, _ radius: CGFloat, _ opaque: Bool) {
    layer.nashiGaussianBlur = radius
    layer.nashiBlurOpaque = opaque
}
