// SPDX-License-Identifier: Apache-2.0

// Model hierarchy and geometry from docs/spec/UIKit/UIView.md.
import Foundation
import CoreGraphics
import NashiUIKitTypes
import QuartzCore
internal import NashiRuntime

@MainActor
@objc(UIResponder)
open class UIResponder: NSObject {
    // KeyboardNotifications Q1–Q3: oracle-recorded names and user-info keys.
    nonisolated public static let keyboardWillShowNotification: NSNotification.Name = NSNotification.Name("UIKeyboardWillShowNotification")
    nonisolated public static let keyboardWillHideNotification: NSNotification.Name = NSNotification.Name("UIKeyboardWillHideNotification")
    nonisolated public static let keyboardFrameEndUserInfoKey: String = "UIKeyboardFrameEndUserInfoKey"
    nonisolated public static let keyboardDidShowNotification: NSNotification.Name = NSNotification.Name("UIKeyboardDidShowNotification")
    nonisolated public static let keyboardDidHideNotification: NSNotification.Name = NSNotification.Name("UIKeyboardDidHideNotification")
    nonisolated public static let keyboardWillChangeFrameNotification: NSNotification.Name = NSNotification.Name("UIKeyboardWillChangeFrameNotification")
    nonisolated public static let keyboardDidChangeFrameNotification: NSNotification.Name = NSNotification.Name("UIKeyboardDidChangeFrameNotification")
    nonisolated public static let keyboardFrameBeginUserInfoKey: String = "UIKeyboardFrameBeginUserInfoKey"
    nonisolated public static let keyboardAnimationDurationUserInfoKey: String = "UIKeyboardAnimationDurationUserInfoKey"
    nonisolated public static let keyboardAnimationCurveUserInfoKey: String = "UIKeyboardAnimationCurveUserInfoKey"
    nonisolated public static let keyboardIsLocalUserInfoKey: String = "UIKeyboardIsLocalUserInfoKey"

    open var next: UIResponder? { /* TouchEvents D24: a plain responder has no next responder. */ nil }
    open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesBegan(touches, with: event) } }
    open func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesMoved(touches, with: event) } }
    open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesEnded(touches, with: event) } }
    open func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { if !touches.isEmpty { next?.touchesCancelled(touches, with: event) } }

    // First responder: docs/spec/UIKit/TextInput.md.
    weak var focusOwner: UIWindow?
    private var focusWindow: UIWindow? {
        if let window = self as? UIWindow { return window }
        if let view = self as? UIView { return view.window }
        if let controller = self as? UIViewController { return controller.viewIfLoaded?.window }
        return nil
    }
    internal var focusEligibility: Bool { /* TextInput R1. */ false }
    open var canBecomeFirstResponder: Bool { focusEligibility }
    internal var focusResignationEligibility: Bool { true }
    internal func focusDidChange() {}
    open var canResignFirstResponder: Bool { focusResignationEligibility }
    open var isFirstResponder: Bool { focusOwner?.focusedResponder === self }
    // TextInput R4: custom key-input views participate in window-wide eligibility reads.
    fileprivate var participatesInKeyInputEligibilityScan: Bool {
        self is UIView && self is UIKeyInput && !(self is UITextField)
    }
    internal func didAcquireFocus() {}
    open func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard let window = focusWindow,
              canBecomeFirstResponder, focusWindow === window else { return false }
        if isFirstResponder { return true }
        if let previous = window.focusedResponder, previous.focusWindow === window {
            guard previous.resignFirstResponder(), focusWindow === window else { return false }
        }
        if window.focusedResponder === self { return true }
        guard window.focusedResponder == nil ||
              window.focusedResponder?.focusWindow !== window else { return false }
        window.focusedResponder?.focusOwner = nil
        window.focusedResponder = self
        focusOwner = window
        didAcquireFocus()
        if self is UIView && self is UIKeyInput {
            for _ in 0..<4 { window.scanKeyInputEligibility(in: window) }
        }
        return focusOwner?.focusedResponder === self
    }
    open func resignFirstResponder() -> Bool {
        guard let window = focusOwner, window.focusedResponder === self,
              canResignFirstResponder, window.focusedResponder === self else { return false }
        window.focusedResponder = nil
        focusOwner = nil
        return true
    }
    fileprivate func moveFocus(to window: UIWindow) {
        guard let previous = focusOwner, previous.focusedResponder === self, previous !== window else { return }
        window.focusedResponder?.focusOwner = nil
        previous.focusedResponder = nil
        window.focusedResponder = self
        focusOwner = window
    }
}

@MainActor
@objc(UIView)
open class UIView: UIResponder, @preconcurrency NSCoding {
    internal weak var owningController: UIViewController?
    open override var next: UIResponder? {
        if let owningController { return owningController }
        return superview
    }
    private let backingLayer: CALayer
    package private(set) var nashiDrawsContent = false
    // The image of the last drawing, with the background and format it was made for.
    internal var nashiBacking: (image: CGImage, opaque: Bool, background: CGColor?)?
    private var ownOpaque = true
    private var assignedScale = false
    private(set) var ownTint: UIColor?
    private var ownTintAdjustment = UIView.TintAdjustmentMode.automatic
    private var layoutPending = true
    private var cachedSubviews: [UIView]?
    private weak var attachedWindow: UIWindow?
    private var hasAttachedWindow = false
    internal var enclosingController: UIViewController? {
        owningController ?? superview?.enclosingController
    }
    private var establishedSafeAreaInsets: UIEdgeInsets = .zero
    private var geometricSafeAreaInsets: UIEdgeInsets = .zero
    private var rootSafeArea: (size: CGSize, insets: UIEdgeInsets)?
    private var retainedSafeAreaFrame: CGRect?
    private var retainsSafeAreaInsets = false
    private struct ScrollInsetGeometry: Equatable {
        var scroll: ObjectIdentifier
        var rect: CGRect
        var viewport: CGSize
        var safe: UIEdgeInsets
        var adjusted: UIEdgeInsets
        var consumed: UIEdgeInsets
        var indicatorTop: CGFloat
    }
    private var establishedScrollInsetGeometry: ScrollInsetGeometry?
    private static var animationsEnabled = true
    // The layer owner is weak and has cleared when the parent begins teardown.
    private var releasingSuperview: Unmanaged<UIView>?
    private static let defaultTint = UIColor(red: 0, green: 136.0 / 255, blue: 1, alpha: 1)

    public init(frame: CGRect) {
        backingLayer = (Self.layerClass as! NSObject.Type).init() as! CALayer
        super.init()
        backingLayer.backingView = self
        backingLayer.bounds = CGRect(origin: .zero, size: frame.size)
        precondition(frame.size.width.isFinite && frame.size.height.isFinite)
        backingLayer.frame = frame
        nashiDrawsContent = !(self is UIImageView) && nashiOverridesDraw
        if let window = self as? UIWindow {
            backingLayer.isHidden = true
            UIApplication.shared.registerWindow(window)
            window.associateWindowScene(UIApplication.shared.windowScene)
        }
        // LayerContents view_defaults: a plain view and its layer start opaque.
        if type(of: self) == UIView.self { backingLayer.isOpaque = true }
        // DrawRect Q1 and Q7: a drawing view starts opaque, marked, at the screen's scale.
        if nashiDrawsContent {
            backingLayer.isOpaque = true
            backingLayer.contentsScale = UIScreen.main.scale
            backingLayer.setNeedsDisplay()
        }
        if self is UIImageView {
            isUserInteractionEnabled = false
            backingLayer.isOpaque = true
            backingLayer.displaysAssignedContents = true
        }
    }
    public override convenience init() { self.init(frame: .zero) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIView.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIView.encode(with:)") }

    open class var layerClass: AnyClass { CALayer.self }
    open var layer: CALayer { backingLayer }
    private var layerSubviews: [UIView] { (layer.sublayers ?? []).compactMap { $0.backingView as? UIView } }
    fileprivate func scanKeyInputEligibility(in window: UIWindow) {
        guard !isHidden, self === window || self.window === window else { return }
        if participatesInKeyInputEligibilityScan {
            _ = canBecomeFirstResponder
            return
        }
        for child in layerSubviews { child.scanKeyInputEligibility(in: window) }
    }
    open var subviews: [UIView] {
        if let cachedSubviews { return cachedSubviews }
        let children = layerSubviews
        cachedSubviews = children
        return children
    }
    open var superview: UIView? {
        releasingSuperview?.takeUnretainedValue() ?? layer.superlayer?.backingView as? UIView
    }
    isolated deinit {
        // V36: teardown visits the original children even if a callback moves one.
        let children = layerSubviews
        for child in children {
            child.releasingSuperview = Unmanaged.passUnretained(self)
        }
        for child in children {
            guard child.layer.superlayer === layer else {
                child.releasingSuperview = nil
                child.removeFromSuperview()
                continue
            }
            willRemoveSubview(child)
            child.willMove(toSuperview: nil)
            // V36: a nested move of this child supersedes its pending detach.
            guard child.layer.superlayer === layer else {
                child.releasingSuperview = nil
                continue
            }
            let hadWindow = child.hasAttachedWindow
            if hadWindow { child.willChangeWindow(nil) }
            child.layer.removeFromSuperlayer()
            cachedSubviews = nil
            child.updateWindow(nil)
            child.releasingSuperview = nil
            if hadWindow { child.didChangeWindow() }
            child.didMoveToSuperview()
        }
    }
    @MainActor @preconcurrency open var frame: CGRect {
        get { layer.frame }
        set {
            precondition(newValue.size.width.isFinite && newValue.size.height.isFinite)
            let previousSize = layer.bounds.size
            layer.frame = newValue
            retainedSafeAreaFrame = nil
            let sizeChanged = previousSize != layer.bounds.size
            retainSafeAreaInsets(viewportSizeChanged: sizeChanged)
            if sizeChanged { autoresizeSubviews(from: previousSize) }
            // view_layout_resizing_bounds_repeat: a layout's own resize asks for no other.
            if sizeChanged && !backingLayer.nashiIsLayingOut { setNeedsLayout() }
        }
    }
    open var bounds: CGRect {
        get { layer.bounds }
        set {
            let previous = layer.bounds
            layer.bounds = newValue
            if previous != layer.bounds {
                retainedSafeAreaFrame = nil
                let sizeChanged = previous.size != layer.bounds.size
                retainSafeAreaInsets(viewportSizeChanged: sizeChanged)
                if sizeChanged { autoresizeSubviews(from: previous.size) }
                // view_layout_moving_origin_repeat, view_layout_resizing_bounds_repeat.
                if !backingLayer.nashiIsLayingOut { setNeedsLayout() }
            }
        }
    }
    open var center: CGPoint {
        get { layer.position }
        set {
            layer.position = newValue
            retainedSafeAreaFrame = nil
            retainSafeAreaInsets()
        }
    }
    open var transform: CGAffineTransform {
        get { layer.affineTransform() }
        set {
            layer.setAffineTransform(newValue)
            let scrollGeometry = self is UIScrollView || enclosingScrollView != nil
            retainsSafeAreaInsets = window != nil && !newValue.isIdentity && !scrollGeometry
            retainedSafeAreaFrame = nil
            if scrollGeometry { retainSafeAreaInsets() }
        }
    }
    open var transform3D: CATransform3D {
        get { layer.transform }
        set {
            layer.transform = newValue
            retainsSafeAreaInsets = false
            retainedSafeAreaFrame = nil
            setNeedsLayout()
            if self is UIScrollView || enclosingScrollView != nil { retainSafeAreaInsets() }
        }
    }
    open var anchorPoint: CGPoint {
        get { layer.anchorPoint }
        set {
            retainSafeAreaFrame()
            layer.anchorPoint = newValue
            if retainedSafeAreaFrame == nil { retainSafeAreaInsets() }
        }
    }
    // I8: anchor changes retain the geometry until another geometry or inset assignment.
    private func retainSafeAreaFrame() {
        guard window != nil, let parent = superview, retainedSafeAreaFrame == nil,
              !(self is UIScrollView), enclosingScrollView == nil else { return }
        retainedSafeAreaFrame = convert(bounds, to: parent)
    }
    open var clipsToBounds: Bool {
        get { layer.masksToBounds }
        set { layer.masksToBounds = newValue }
    }
    open var isHidden: Bool {
        get { layer.isHidden }
        set {
            layer.isHidden = newValue
            if !newValue && window != nil && hasPendingDrawing { UIView.scheduleDrawing() }
        }
    }
    // Internal content can start faded independently of its backing layer.
    internal var initialContentAlpha: CGFloat?
    open var alpha: CGFloat {
        get { initialContentAlpha ?? CGFloat(layer.opacity) }
        set {
            initialContentAlpha = nil
            layer.opacity = Float(newValue)
            if layer.opacity > 0 && window != nil && hasPendingDrawing { UIView.scheduleDrawing() }
        }
    }
    open var backgroundColor: UIColor? {
        get { layer.backgroundColor.map(UIColor.init(cgColor:)) }
        set {
            dynamicBackground = newValue?.isDynamic == true ? newValue : nil
            let previous = layer.backgroundColor
            layer.backgroundColor = newValue?.resolvedColor(with: styleTraits).cgColor
            resolvedBackground = layer.backgroundColor
            redrawForBackground(replacing: previous)
            backgroundColorDidChange()
        }
    }
    // DrawRect Q5 and Q14.
    private func redrawForBackground(replacing previous: CGColor?) {
        guard nashiDrawsContent && previous != layer.backgroundColor else { return }
        applyLayerOpacity()
        layer.setNeedsDisplay()
    }
    private var dynamicBackground: UIColor?
    private var resolvedBackground: CGColor?
    // A color written to the layer itself since then stays.
    private func resolveDynamicBackground() {
        guard let dynamicBackground, layer.backgroundColor == resolvedBackground else { return }
        let color = dynamicBackground.resolvedColor(with: styleTraits).cgColor
        guard color != resolvedBackground else { return }
        let previous = layer.backgroundColor
        layer.backgroundColor = color
        resolvedBackground = color
        redrawForBackground(replacing: previous)
        backgroundColorDidChange()
    }
    internal func backgroundColorDidChange() {}
    internal var reportsNilTint = false
    // A sheet dims the tint of what it covers (docs/spec/UIKit/UIViewController.md, "Tint behind a sheet").
    internal var dimsTintForSheet = false {
        didSet { if dimsTintForSheet != oldValue { notifySubtreeTintChange() } }
    }
    private var isTintDimmed: Bool { dimsTintForSheet || superview?.isTintDimmed == true }
    // One dimmed object for each source, so that a dynamic tint compares equal to itself.
    private var lastDimmedTint: (source: UIColor, result: UIColor)?
    private func dimmed(_ color: UIColor) -> UIColor {
        if let last = lastDimmedTint, last.source === color { return last.result }
        let result = color.dimmedTint
        lastDimmedTint = (color, result)
        return result
    }
    open var tintColor: UIColor! {
        get {
            if reportsNilTint { return nil }
            // The adjustment mode dims once, whether or not a sheet also covers the view.
            if tintAdjustmentMode == .dimmed {
                guard let color = undimmedTint else { return nil }
                return Self.adjustmentDimmed(color)
            }
            if let ownTint { return isTintDimmed ? dimmed(ownTint) : ownTint }
            if let parent = superview {
                // A child that leaves a dimmed mode reads the color below the parent's dimming.
                if parent.tintAdjustmentMode == .dimmed {
                    let color = parent.undimmedTint ?? Self.defaultTint
                    return isTintDimmed ? dimmed(color) : color
                }
                if let inherited = parent.tintColor {
                    return dimsTintForSheet && !parent.isTintDimmed ? dimmed(inherited) : inherited
                }
            }
            if superview == nil && self is UIWindow { return nil }
            let tint = traitCollection.userInterfaceStyle == .dark ? UIColor.systemBlue.resolvedColor(with: traitCollection) : Self.defaultTint
            return isTintDimmed ? dimmed(tint) : tint
        }
        set {
            let previous = tintColor
            ownTint = newValue
            if previous != tintColor { notifyTintChange() }
        }
    }
    internal var inheritsDefaultTint: Bool { ownTint == nil && superview?.inheritsDefaultTint != false }
    private func notifySubtreeTintChange() {
        tintColorDidChange()
        for child in subviews { child.notifySubtreeTintChange() }
    }
    private var undimmedTint: UIColor? {
        if reportsNilTint { return nil }
        if let ownTint { return ownTint }
        if let superview { return superview.undimmedTint }
        return self is UIWindow ? nil : Self.defaultTint
    }
    // UIImageView Q27: the gray of the color, at four fifths of its alpha.
    private static func adjustmentDimmed(_ color: UIColor) -> UIColor {
        guard let space = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2),
              let gray = color.cgColor.converted(to: space, intent: .defaultIntent, options: nil)?.components,
              gray.count == 2 else { nashiUnimplemented("UIView.tintColor dimmed") }
        return UIColor(white: gray[0], alpha: gray[1] * 0.8)
    }
    private func notifyTintAdjustmentChange() {
        tintColorDidChange()
        for child in subviews where child.ownTintAdjustment == .automatic { child.notifyTintAdjustmentChange() }
    }
    internal func tintDidChange() {}
    private func notifyTintChange() {
        tintDidChange()
        tintColorDidChange()
        for child in subviews where child.ownTint == nil { child.notifyTintChange() }
    }
    // Default callback has no work (docs/spec/UIKit/UIView.md, Appearance).
    open func tintColorDidChange() {}
    open var window: UIWindow? { attachedWindow }
    private func updateWindow(_ newWindow: UIWindow?) {
        if attachedWindow !== newWindow {
            rootSafeArea = nil
            retainedSafeAreaFrame = nil
            retainsSafeAreaInsets = false
        }
        if let newWindow {
            moveFocus(to: newWindow)
            owningController?.moveFocus(to: newWindow)
        }
        let entersWindow = newWindow != nil && attachedWindow !== newWindow
        attachedWindow = newWindow
        hasAttachedWindow = newWindow != nil
        if entersWindow && nashiDrawsContent {
            // DrawRect Q14: the window's screen gives the scale.
            if layer.contentsScale != UIScreen.main.scale {
                layer.contentsScale = UIScreen.main.scale
                layer.setNeedsDisplay()
            }
            UIView.scheduleDrawing()
        }
        establishedScrollInsetGeometry = nil
        for child in layerSubviews { child.updateWindow(newWindow) }
    }
    open var tag: Int = 0
    open func viewWithTag(_ tag: Int) -> UIView? {
        if self.tag == tag { return self }
        for child in subviews {
            if let found = child.viewWithTag(tag) { return found }
        }
        return nil
    }
    open func isDescendant(of view: UIView) -> Bool {
        self === view || superview?.isDescendant(of: view) == true
    }
    open func didAddSubview(_ subview: UIView) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willRemoveSubview(_ subview: UIView) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willMove(toSuperview newSuperview: UIView?) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func didMoveToSuperview() { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func willMove(toWindow newWindow: UIWindow?) { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }
    open func didMoveToWindow() { /* Default callback: docs/spec/UIKit/UIView.md, Callbacks. */ }

    private func willChangeWindow(_ newWindow: UIWindow?) {
        willMove(toWindow: newWindow)
        for child in subviews { child.willChangeWindow(newWindow) }
    }
    private var enclosingScrollView: UIScrollView? {
        var ancestor = superview
        while let view = ancestor {
            if let scroll = view as? UIScrollView { return scroll }
            ancestor = view.superview
        }
        return nil
    }
    private func retainScrollContentInsets(in scroll: UIScrollView) -> Bool {
        let geometry = ScrollInsetGeometry(scroll: ObjectIdentifier(scroll),
            rect: convert(bounds, to: scroll), viewport: scroll.bounds.size,
            safe: scroll.safeAreaInsets, adjusted: scroll.adjustedContentInset,
            consumed: scroll.safeAreaContentInset, indicatorTop: scroll.indicatorTopPadding)
        // Growing the content alone does not invalidate an established descendant
        // exclusion region when the viewport and its adjustment remain the same.
        guard geometry != establishedScrollInsetGeometry else { return applyControllerSafeAreaInsets() }
        let inset = geometry.adjusted
        let viewport = geometry.viewport
        let content = scroll.contentSize
        guard content.width.isFinite, content.height.isFinite,
              viewport.width.isFinite, viewport.height.isFinite,
              inset.top.isFinite, inset.left.isFinite, inset.bottom.isFinite, inset.right.isFinite else { return false }

        let fitsWidth = content.width <= viewport.width - inset.left - inset.right
        let fitsHeight = content.height <= viewport.height - inset.top - inset.bottom
        let region = CGRect(x: fitsWidth ? -inset.left : 0, y: fitsHeight ? -inset.top : 0,
                            width: fitsWidth ? viewport.width : content.width,
                            height: fitsHeight ? viewport.height : content.height)
        let safe = geometry.safe
        let consumed = geometry.consumed
        let excluded = UIEdgeInsets(top: max(0, safe.top - consumed.top),
                                    left: max(0, safe.left - consumed.left),
                                    bottom: max(0, safe.bottom - consumed.bottom),
                                    right: max(0, safe.right - consumed.right))
        establishedScrollInsetGeometry = geometry
        return establishInsets(for: geometry.rect, in: region, excluded: excluded,
                               indicatorTopExclusion: geometry.indicatorTop, indicatorBottomExclusion: 0)
    }

    internal func retainSafeAreaInsets(viewportSizeChanged: Bool = false) {
        var changed = false
        let host = (self as? UIWindow) ?? window
        if !retainsSafeAreaInsets, let host, host.hasEstablishedSafeArea {
            if let scroll = enclosingScrollView {
                changed = retainScrollContentInsets(in: scroll)
            } else {
                // The pinned screen's inset, limited by the host's excluded regions.
                let indicator = InterfaceGeometry.indicatorExclusion
                let screenFrame = host.screen.bounds
                let rect: CGRect
                if self === host {
                    rect = host.frame
                } else if let retainedSafeAreaFrame, let parent = superview {
                    rect = parent.convert(retainedSafeAreaFrame, to: host).offsetBy(dx: host.frame.minX, dy: host.frame.minY)
                } else {
                    rect = convert(bounds, to: host).offsetBy(dx: host.frame.minX, dy: host.frame.minY)
                }
                changed = establishInsets(for: rect, in: screenFrame,
                    excluded: InterfaceGeometry.screenExclusion,
                    indicatorTopExclusion: indicator.top, indicatorBottomExclusion: indicator.bottom)
            }
        } else if host == nil, enclosingController?.participatesInLayout == true {
            geometricSafeAreaInsets = .zero
            changed = applyControllerSafeAreaInsets()
        }
        if changed || viewportSizeChanged {
            if changed || !backingLayer.nashiIsLayingOut { layoutPending = true }
            screenGeometryDidChange(viewportSizeChanged: viewportSizeChanged)
        }
    }
    internal func establishInsets(for rect: CGRect, in region: CGRect, excluded: UIEdgeInsets,
                                  indicatorTopExclusion: CGFloat, indicatorBottomExclusion: CGFloat) -> Bool {
        geometricSafeAreaInsets = UIEdgeInsets(
            top: min(excluded.top, max(0, region.minY + excluded.top - rect.minY)),
            left: min(excluded.left, max(0, region.minX + excluded.left - rect.minX)),
            bottom: min(excluded.bottom, max(0, rect.maxY - region.maxY + excluded.bottom)),
            right: min(excluded.right, max(0, rect.maxX - region.maxX + excluded.right)))
        return applyControllerSafeAreaInsets()
    }
    internal func screenGeometryDidChange(viewportSizeChanged: Bool) {}
    fileprivate func refreshRetainedSafeAreaInsets() {
        // Scroll content establishes its own safe area during layout, after
        // its scroll ancestor has established the adjusted insets.
        guard enclosingScrollView == nil else { return }
        retainSafeAreaInsets()
        for child in layerSubviews { child.refreshRetainedSafeAreaInsets() }
    }
    private func didChangeWindow() {
        for child in subviews { child.didChangeWindow() }
        (self as? UIImageView)?.windowDidChange()
        didMoveToWindow()
    }
    // Window changes notify the outermost controllers in a moved view subtree.
    // Each controller forwards appearance to its contained controllers itself.
    internal var outermostViewControllers: [UIViewController] {
        if let owningController { return [owningController] }
        return subviews.flatMap { $0.outermostViewControllers }
    }
    private func attach(_ view: UIView, position: ([CALayer]) -> Int) {
        precondition(!isDescendant(of: view), "View hierarchy must be acyclic")
        let oldParent = view.superview
        let moved = oldParent !== self
        let newWindow = self as? UIWindow ?? window
        let windowChanged = view.window !== newWindow
        let previousTint = view.tintColor
        let previousDefaultTint = view.inheritsDefaultTint, previousDimmed = view.isTintDimmed
        let previousStyle = view.effectiveUserInterfaceStyle
        let controllers = moved && windowChanged ? view.outermostViewControllers : []
        if moved {
            if windowChanged, newWindow == nil { view.relinquishFocusForRemoval() }
            if windowChanged, view.window != nil {
                for controller in controllers {
                    controller.childViewWillDetach(throughAncestor: controller !== view.owningController)
                }
            }
            if windowChanged, newWindow != nil {
                for controller in controllers { controller.childViewWillAttach(to: self) }
            }
            if windowChanged { view.willChangeWindow(newWindow) }
            oldParent?.willRemoveSubview(view)
            view.willMove(toSuperview: self)
        }
        var layers = layer.sublayers ?? []
        let parentAfterCallbacks = view.superview
        layers.removeAll { $0 === view.layer }
        let index = position(layers)
        layers.insert(view.layer, at: index)
        layer.sublayers = layers
        view.releasingSuperview = nil
        oldParent?.cachedSubviews = nil
        cachedSubviews = nil
        if moved {
            view.retainedSafeAreaFrame = nil
            view.retainsSafeAreaInsets = false
            if windowChanged || parentAfterCallbacks === oldParent || newWindow != nil
                || view.owningController?.rootPresentationWindow == nil {
                view.updateWindow(newWindow)
            }
            view.refreshRetainedSafeAreaInsets()
            if windowChanged { view.didChangeWindow() }
            view.didMoveToSuperview()
            view.coveredUserInterfaceStyle = nil
            view.coveredElevation = false
            view.refreshStyle(from: previousStyle)
            view.refreshSafeArea()
            if newWindow != nil {
                for controller in controllers { controller.childViewDidAttach() }
            }
        }
        markForSubviewChange()
        // A23: a child moved within one window keeps its appearance, while
        // both its old and new containers need a new layout pass.
        if moved, !windowChanged, newWindow != nil,
           let oldParent, let oldHost = oldParent.enclosingController,
           let newHost = enclosingController, oldHost !== newHost,
           !view.outermostViewControllers.isEmpty {
            oldParent.markForSubviewChange()
            newHost.scheduleContainerLayout()
            oldHost.scheduleContainerLayout()
        }
        didAddSubview(view)
        if moved {
            // The default tint differs by style alone, and the style change has made that call.
            let styleAlone = previousDefaultTint && view.inheritsDefaultTint && previousDimmed == view.isTintDimmed
            if previousTint != view.tintColor && !styleAlone { view.notifyTintChange() }
            else if view.ownTint != nil {
                for child in view.subviews where child.ownTint == nil { child.notifyTintChange() }
            }
        }
    }
    open func addSubview(_ view: UIView) { attach(view) { $0.count } }
    // A sublayer that a framework class draws into: subview indices pass over it.
    internal var privateSublayer: CALayer? { nil }
    private func sublayerIndices(_ layers: [CALayer]) -> [Int] {
        layers.indices.filter { layers[$0] !== privateSublayer }
    }
    open func insertSubview(_ view: UIView, at index: Int) {
        guard index >= 0 else { return }
        attach(view) { layers in
            let indices = self.sublayerIndices(layers)
            return index < indices.count ? indices[index] : layers.count
        }
    }
    private func insert(_ view: UIView, relativeTo sibling: UIView, above: Bool) {
        guard view !== sibling else { return }
        attach(view) { layers in
            layers.firstIndex { $0 === sibling.layer }.map { $0 + (above ? 1 : 0) } ?? layers.count
        }
    }
    open func insertSubview(_ view: UIView, aboveSubview siblingSubview: UIView) {
        insert(view, relativeTo: siblingSubview, above: true)
    }
    open func insertSubview(_ view: UIView, belowSubview siblingSubview: UIView) {
        insert(view, relativeTo: siblingSubview, above: false)
    }
    open func bringSubviewToFront(_ view: UIView) {
        guard view.superview === self else { return }
        layer.addSublayer(view.layer)
        cachedSubviews = nil
        markForSubviewChange()
    }
    open func sendSubviewToBack(_ view: UIView) {
        guard view.superview === self else { return }
        layer.insertSublayer(view.layer, at: 0)
        cachedSubviews = nil
        markForSubviewChange()
    }
    open func exchangeSubview(at index1: Int, withSubviewAt index2: Int) {
        var layers = layer.sublayers ?? []
        let indices = sublayerIndices(layers)
        guard indices.indices.contains(index1), indices.indices.contains(index2) else { return }
        layers.swapAt(indices[index1], indices[index2])
        layer.sublayers = layers
        cachedSubviews = nil
        markForSubviewChange()
    }
    // As for a sublayer change: a view's own layout is not asked for again by it
    // (view_layout_adding_sublayer_repeat).
    private func markForSubviewChange() {
        if !backingLayer.nashiIsLayingOut { setNeedsLayout() }
    }
    private func relinquishFocusForRemoval() {
        if let responder = window?.focusedResponder,
           let focusedView = (responder as? UIView) ?? (responder as? UIViewController)?.viewIfLoaded,
           focusedView.isDescendant(of: self),
           (responder as? any HostedTextInput)?.hosting?.holdsFocus != true {
            if !responder.resignFirstResponder(), responder.isFirstResponder {
                _ = responder.resignFirstResponder()
            }
        }
    }
    open func removeFromSuperview() {
        guard let parent = superview else { return }
        let previousStyle = effectiveUserInterfaceStyle
        let hadWindow = window != nil
        if hadWindow {
            relinquishFocusForRemoval()
            for controller in outermostViewControllers {
                controller.childViewWillDetach(throughAncestor: controller !== owningController)
            }
        }
        parent.willRemoveSubview(self)
        willMove(toSuperview: nil)
        if hadWindow { willChangeWindow(nil) }
        layer.removeFromSuperlayer()
        releasingSuperview = nil
        updateWindow(nil)
        parent.cachedSubviews = nil
        parent.markForSubviewChange()
        if hadWindow { didChangeWindow() }
        didMoveToSuperview()
        refreshStyle(from: previousStyle)
    }
    open func convert(_ point: CGPoint, to view: UIView?) -> CGPoint {
        guard let target = view ?? window else { return point }
        if point.x == .infinity || point.y == .infinity { return point }
        return Self.convertedPoint(layer.convert(point, to: target.layer))
    }
    open func convert(_ point: CGPoint, from view: UIView?) -> CGPoint {
        guard let source = view ?? window else { return point }
        if point.x == .infinity || point.y == .infinity { return point }
        return Self.convertedPoint(layer.convert(point, from: source.layer))
    }
    private static func convertedPoint(_ point: CGPoint) -> CGPoint {
        point.x.isFinite && point.y.isFinite ? point : CGRect.infinite.origin
    }
    open func convert(_ rect: CGRect, to view: UIView?) -> CGRect {
        guard let target = view ?? window else { return rect }
        return layer.convert(rect, to: target.layer)
    }
    open func convert(_ rect: CGRect, from view: UIView?) -> CGRect {
        guard let source = view ?? window else { return rect }
        return layer.convert(rect, from: source.layer)
    }
    open func setNeedsLayout() { nashiLayerNeedsLayout() }
    package var nashiViewNeedsLayout: Bool { layoutPending }
    // The layer's mark stops here: an override of setNeedsLayout() may mark the layer.
    package func nashiLayerNeedsLayout() {
        layoutPending = true
        if window != nil { CATransaction.nashiNeedsCommit() }
    }
    open func layoutIfNeeded() {
        if let window = self as? UIWindow {
            window.layoutWindowIfNeeded()
        } else {
            layoutViewHierarchyIfNeeded()
        }
    }
    fileprivate func layoutViewHierarchyIfNeeded() {
        layoutOwnViewIfNeeded()
        for child in subviews { child.layoutIfNeeded() }
    }
    fileprivate func layoutOwnViewIfNeeded() {
        owningController?.applyTraitOverrides()
        ((self as? UIWindow) ?? window)?.hasEstablishedSafeArea = true
        retainSafeAreaInsets()
        let needsLayout = layoutPending
        layoutPending = false
        let attachmentLayout = owningController?.beginAttachmentLayout() == true
        if needsLayout || attachmentLayout { backingLayer.nashiLayOut() }
    }
    // What the backing layer's default layoutSublayers() asks of its view.
    package func nashiLayoutSublayers() {
        let controller = owningController.flatMap { $0.participatesInLayout ? $0 : nil }
        // `current` holds the view's traits in layout methods (UITraitCollection.md, "Current collection").
        styleTraits.performAsCurrent {
            controller?.viewWillLayoutSubviews()
            layoutSubviews()
            layoutBackingContents()
            controller?.viewDidLayoutSubviews()
        }
    }

    // The drawing state is observed for plain views and the app's subclasses of
    // them; an image view keeps its own.
    private var sharesViewDrawingState: Bool { self is UIImageView || nashiIsPlainView }
    // A plain view or an app's subclass of it: no class of these frameworks lies
    // between its own and UIView, so none draws content of its own.
    package var nashiIsPlainView: Bool {
        var next: AnyClass? = type(of: self)
        while let current = next, current != UIView.self {
            let name = String(reflecting: current)
            if name.hasPrefix("UIKit.") || name.hasPrefix("SwiftUI.") { return false }
            next = class_getSuperclass(current)
        }
        return true
    }
    // SwiftUI's views ask for their next layout while they render; it waits for the next turn.
    fileprivate var nashiLaysOutPerTurn: Bool { String(reflecting: type(of: self)).hasPrefix("SwiftUI.") }
    private func applyLayerOpacity() {
        // DrawRect Q5: a translucent background makes a drawing view's layer nonopaque.
        let background = nashiDrawsContent ? layer.backgroundColor : nil
        layer.isOpaque = ownOpaque && (background.map { $0.alpha >= 1 } ?? true)
    }
    open var isOpaque: Bool {
        get {
            if self is UIImageView { return layer.isOpaque }
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.isOpaque") }
            return ownOpaque
        }
        set {
            if self is UIImageView { layer.isOpaque = newValue; return }
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.isOpaque") }
            ownOpaque = newValue
            applyLayerOpacity()
        }
    }
    open var tintAdjustmentMode: UIView.TintAdjustmentMode {
        get {
            if ownTintAdjustment != .automatic { return ownTintAdjustment }
            return superview?.tintAdjustmentMode ?? .normal
        }
        set {
            let previous = tintAdjustmentMode
            ownTintAdjustment = newValue
            if previous != tintAdjustmentMode { notifyTintAdjustmentChange() }
        }
    }
    internal private(set) var clearsContext = true
    open var clearsContextBeforeDrawing: Bool {
        get {
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.clearsContextBeforeDrawing") }
            return clearsContext
        }
        set {
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.clearsContextBeforeDrawing") }
            clearsContext = newValue
        }
    }
    open var mask: UIView? {
        get { nashiUnimplemented("UIView.mask") }
        set { nashiUnimplemented("UIView.mask") }
    }
    open var isUserInteractionEnabled = true
    open var isMultipleTouchEnabled = false
    open var isExclusiveTouch: Bool {
        get { nashiUnimplemented("UIView.isExclusiveTouch") }
        set { nashiUnimplemented("UIView.isExclusiveTouch") }
    }
    open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !isHidden, isUserInteractionEnabled, alpha > CGFloat(Float(0.01)), self.point(inside: point, with: event) else { return nil }
        for child in subviews.reversed() {
            if let hit = child.hitTest(child.convert(point, from: self), with: event) { return hit }
        }
        return self
    }
    open func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        point.x >= bounds.minX && point.x < bounds.maxX && point.y >= bounds.minY && point.y < bounds.maxY
    }
    private var recognizers: [UIGestureRecognizer]?
    open var gestureRecognizers: [UIGestureRecognizer]? {
        get { recognizers }
        set {
            for recognizer in recognizers ?? [] { removeGestureRecognizer(recognizer) }
            for recognizer in newValue ?? [] where recognizer.view == nil || recognizer.view === self {
                addGestureRecognizer(recognizer)
            }
        }
    }
    open func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        guard gestureRecognizer.owner !== self else { return }
        gestureRecognizer.owner?.removeGestureRecognizer(gestureRecognizer)
        gestureRecognizer.owner = self
        if recognizers == nil { recognizers = [] }
        recognizers?.append(gestureRecognizer)
    }
    open func removeGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        guard gestureRecognizer.owner === self else { return }
        recognizers?.removeAll { $0 === gestureRecognizer }
        gestureRecognizer.owner = nil
    }
    open func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { /* TouchEvents D41: true by default. */ true }
    open func updateTraitsIfNeeded() { nashiUnimplemented("UIView.updateTraitsIfNeeded()") }
    open var preservesSuperviewLayoutMargins: Bool {
        get { nashiUnimplemented("UIView.preservesSuperviewLayoutMargins") }
        set { nashiUnimplemented("UIView.preservesSuperviewLayoutMargins") }
    }
    open func layoutMarginsDidChange() { nashiUnimplemented("UIView.layoutMarginsDidChange()") }
    open var safeAreaInsets: UIEdgeInsets { establishedSafeAreaInsets }
    open func safeAreaInsetsDidChange() { /* UIViewController memo D26: setSafeArea delivers this subclass callback. */ }
    internal func setSafeArea(_ insets: UIEdgeInsets) {
        guard insets != establishedSafeAreaInsets else { return }
        establishedSafeAreaInsets = insets
        if owningController?.participatesInLayout == true { setNeedsLayout() }
        safeAreaInsetsDidChange()
        owningController?.viewSafeAreaInsetsDidChange()
    }
    private func applyControllerSafeAreaInsets() -> Bool {
        let previous = establishedSafeAreaInsets
        var insets = geometricSafeAreaInsets
        let host = (self as? UIWindow) ?? window
        if let host, self === host, host.rootViewController != nil {
            let screen = host.screen.bounds
            let excluded = InterfaceGeometry.screenExclusion
            let top = frame.maxY > screen.maxY ? excluded.top : screen.minY + excluded.top - frame.minY
            // A window lower than the inset still reports all of it (SwiftUI/Layout/ignored_safe_area_low_window).
            insets.top = max(0, min(excluded.top, top))
            insets.bottom = max(0, min(bounds.height, excluded.bottom, insets.bottom))
        } else if enclosingScrollView == nil, let parent = superview {
            let safe = parent.safeAreaInsets
            let base = parent.geometricSafeAreaInsets
            let rect = retainedSafeAreaFrame ?? convert(bounds, to: parent)
            func projected(_ inset: CGFloat, distance: CGFloat) -> CGFloat {
                max(0, min(inset, inset - distance))
            }
            let top = rect.minY - parent.bounds.minY
            let left = rect.minX - parent.bounds.minX
            let bottom = parent.bounds.maxY - rect.maxY
            let right = parent.bounds.maxX - rect.maxX
            if parent.owningController != nil, owningController == nil, !(self is UIScrollView) {
                // I8: content of a controller root uses its established safe area in local coordinates.
                insets = UIEdgeInsets(top: projected(safe.top, distance: top),
                                     left: projected(safe.left, distance: left),
                                     bottom: projected(safe.bottom, distance: bottom),
                                     right: projected(safe.right, distance: right))
            } else if safe != base {
                insets.top += projected(safe.top, distance: top) - projected(base.top, distance: top)
                insets.left += projected(safe.left, distance: left) - projected(base.left, distance: left)
                insets.bottom += projected(safe.bottom, distance: bottom) - projected(base.bottom, distance: bottom)
                insets.right += projected(safe.right, distance: right) - projected(base.right, distance: right)
            }
        } else if host == nil, superview == nil, owningController?.participatesInLayout == true {
            // A detached controller that has completed manual appearance lays out with the fallback top inset (A11).
            insets.top = 54
        }
        // I2: a controller root's system insets update on resizing, not on an origin-only window move.
        if let host, let controller = owningController, host.rootViewController === controller {
            if let rootSafeArea, rootSafeArea.size == bounds.size {
                insets = rootSafeArea.insets
            } else {
                if bounds.height >= 480 { insets.top = InterfaceGeometry.screenExclusion.top }
                rootSafeArea = (bounds.size, insets)
            }
        } else {
            rootSafeArea = nil
        }
        if let child = owningController,
           let navigation = (child.parent as? UINavigationController) ?? (superview?.enclosingController as? UINavigationController),
           navigation.containsDisplayedController(child) {
            insets.top = max(insets.top, navigation.navigationContentInset)
        }
        if let extra = owningController?.additionalSafeAreaInsets {
            insets.top += extra.top
            insets.left += extra.left
            insets.bottom += extra.bottom
            insets.right += extra.right
        }
        setSafeArea(insets)
        return establishedSafeAreaInsets != previous
    }
    internal func refreshSafeArea(includingDescendants: Bool = true) {
        guard enclosingScrollView == nil else { return }
        retainSafeAreaInsets()
        if includingDescendants {
            for child in layerSubviews { child.refreshRetainedSafeAreaInsets() }
        }
    }
    internal func refreshSafeAreaAfterAdditionalInsets() {
        retainedSafeAreaFrame = nil
        refreshSafeArea(includingDescendants: false)
        // I7: contained controller roots observe the new parent insets before their own setters run.
        for child in subviews where child.owningController != nil {
            child.refreshSafeArea(includingDescendants: false)
        }
    }
    open var layoutMargins: UIEdgeInsets {
        get { nashiUnimplemented("UIView.layoutMargins") }
        set { nashiUnimplemented("UIView.layoutMargins") }
    }
    open func edgeInsets(for region: UIView.LayoutRegion) -> UIEdgeInsets { nashiUnimplemented("UIView.edgeInsets(for:)") }
    open var insetsLayoutMarginsFromSafeArea: Bool {
        get { nashiUnimplemented("UIView.insetsLayoutMarginsFromSafeArea") }
        set { nashiUnimplemented("UIView.insetsLayoutMarginsFromSafeArea") }
    }
    open func systemLayoutSizeFitting(_ targetSize: CGSize) -> CGSize { nashiUnimplemented("UIView.systemLayoutSizeFitting(_:)") }
    // UIImageView Q4–Q8.
    open var intrinsicContentSize: CGSize {
        guard let view = self as? UIImageView else { nashiUnimplemented("UIView.intrinsicContentSize") }
        guard let image = view.sizingImage, image.isSymbolImage || image.cgImage != nil else { return CGSize(width: -1, height: -1) }
        let insets = image.alignmentRectInsets
        return CGSize(width: image.size.width - insets.left - insets.right,
                      height: image.size.height - insets.top - insets.bottom)
    }
    open func invalidateIntrinsicContentSize() { nashiUnimplemented("UIView.invalidateIntrinsicContentSize()") }
    open var alignmentRectInsets: UIEdgeInsets { nashiUnimplemented("UIView.alignmentRectInsets") }
    open func alignmentRect(forFrame frame: CGRect) -> CGRect { nashiUnimplemented("UIView.alignmentRect(forFrame:)") }
    open func frame(forAlignmentRect alignmentRect: CGRect) -> CGRect { nashiUnimplemented("UIView.frame(forAlignmentRect:)") }
    open var forFirstBaselineLayout: UIView { nashiUnimplemented("UIView.forFirstBaselineLayout") }
    open var forLastBaselineLayout: UIView { nashiUnimplemented("UIView.forLastBaselineLayout") }
    open func needsUpdateConstraints() -> Bool { nashiUnimplemented("UIView.needsUpdateConstraints()") }
    open func setNeedsUpdateConstraints() { nashiUnimplemented("UIView.setNeedsUpdateConstraints()") }
    open func updateConstraints() { nashiUnimplemented("UIView.updateConstraints()") }
    open func updateConstraintsIfNeeded() { nashiUnimplemented("UIView.updateConstraintsIfNeeded()") }
    open var hasAmbiguousLayout: Bool { nashiUnimplemented("UIView.hasAmbiguousLayout") }
    open func exerciseAmbiguityInLayout() { nashiUnimplemented("UIView.exerciseAmbiguityInLayout()") }
    private static let imageGravities: [CALayerContentsGravity] = [
        .resize, .resizeAspect, .resizeAspectFill, .resize, .center, .bottom, .top,
        .left, .right, .bottomLeft, .bottomRight, .topLeft, .topRight
    ]
    // UIImageView Q12 and Q15.
    open var contentMode: UIView.ContentMode {
        get {
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.contentMode") }
            if layer.needsDisplayOnBoundsChange { return .redraw }
            return ContentMode(rawValue: Self.imageGravities.firstIndex(of: layer.contentsGravity) ?? 4)!
        }
        set {
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.contentMode") }
            guard Self.imageGravities.indices.contains(newValue.rawValue) else {
                if self is UIImageView { nashiUnimplemented("UIView.contentMode") }
                // DrawRect Q3: an unnamed value changes nothing.
                return
            }
            layer.needsDisplayOnBoundsChange = newValue == .redraw
            if newValue != .redraw { layer.contentsGravity = Self.imageGravities[newValue.rawValue] }
        }
    }
    open func sizeThatFits(_ size: CGSize) -> CGSize {
        if let label = self as? UILabel { return label.nashiSizeThatFits(size) }
        guard let view = self as? UIImageView else { nashiUnimplemented("UIView.sizeThatFits(_:)") }
        return view.sizingImage?.size ?? .zero
    }
    open func sizeToFit() {
        guard self is UIImageView else { nashiUnimplemented("UIView.sizeToFit()") }
        frame = CGRect(origin: frame.origin, size: sizeThatFits(bounds.size))
    }
    open var autoresizesSubviews: Bool {
        get { nashiUnimplemented("UIView.autoresizesSubviews") }
        set { nashiUnimplemented("UIView.autoresizesSubviews") }
    }
    // The default controller view has a recorded initial mask (AppLaunch Q14).
    // General autoresizing awaits its own implementation.
    internal var initialAutoresizingMask: UIView.AutoresizingMask?
    internal var assignedAutoresizingMask: UIView.AutoresizingMask = []
    open var autoresizingMask: UIView.AutoresizingMask {
        get {
            guard let initialAutoresizingMask else { nashiUnimplemented("UIView.autoresizingMask") }
            return initialAutoresizingMask
        }
        set { assignAutoresizingMask(newValue) }
    }
    // Default without constraints: https://developer.apple.com/documentation/uikit/uiview/layoutsubviews()
    open func layoutSubviews() {}
    internal func layoutBackingContents() {}
    // docs/spec/UIKit/UIView.md, default_layout_constants.
    open class var requiresConstraintBasedLayout: Bool { false }
    open var translatesAutoresizingMaskIntoConstraints: Bool {
        get { nashiUnimplemented("UIView.translatesAutoresizingMaskIntoConstraints") }
        set { nashiUnimplemented("UIView.translatesAutoresizingMaskIntoConstraints") }
    }
    // The default draws nothing: https://developer.apple.com/documentation/uikit/uiview/draw(_:)
    @objc(drawRect:) open func draw(_ rect: CGRect) {
        guard nashiIsPlainView else { nashiUnimplemented("UIView.draw(_:)") }
    }
    // UIImageView Q11 and Q40, DrawRect Q10.
    open func setNeedsDisplay() {
        guard nashiDrawsContent || sharesViewDrawingState else { nashiUnimplemented("UIView.setNeedsDisplay()") }
        layer.setNeedsDisplay()
    }
    open func setNeedsDisplay(_ rect: CGRect) {
        guard nashiDrawsContent || sharesViewDrawingState else { nashiUnimplemented("UIView.setNeedsDisplay(_:)") }
        layer.setNeedsDisplay(rect)
    }
    private var imageViewScale: CGFloat = 1
    open var contentScaleFactor: CGFloat {
        get {
            if self is UIImageView { return imageViewScale }
            // The scale a view without drawing takes on in a window is not observed.
            guard sharesViewDrawingState, nashiDrawsContent || assignedScale || window == nil else {
                nashiUnimplemented("UIView.contentScaleFactor")
            }
            return layer.contentsScale
        }
        set {
            if self is UIImageView {
                imageViewScale = newValue
                layer.contentsScale = newValue
                return
            }
            guard sharesViewDrawingState else { nashiUnimplemented("UIView.contentScaleFactor") }
            // DrawRect Q6: zero stands for the screen's scale.
            let scale = newValue == 0 ? UIScreen.main.scale : newValue
            assignedScale = true
            guard scale != layer.contentsScale else { return }
            layer.contentsScale = scale
            if nashiDrawsContent { layer.setNeedsDisplay() }
        }
    }
    open var canBecomeFocused: Bool { nashiUnimplemented("UIView.canBecomeFocused") }
    // docs/spec/UIKit/UIView.md, animation_enabled_state (outside animation blocks).
    open class var inheritedAnimationDuration: TimeInterval { 0 }
    open var isFocused: Bool { nashiUnimplemented("UIView.isFocused") }
    open var focusGroupIdentifier: String? {
        get { nashiUnimplemented("UIView.focusGroupIdentifier") }
        set { nashiUnimplemented("UIView.focusGroupIdentifier") }
    }
    open var appliedContentSizeCategoryLimitsDescription: String { nashiUnimplemented("UIView.appliedContentSizeCategoryLimitsDescription") }
    open var restorationIdentifier: String? {
        get { nashiUnimplemented("UIView.restorationIdentifier") }
        set { nashiUnimplemented("UIView.restorationIdentifier") }
    }
    open func encodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIView.encodeRestorableState(with:)") }
    open func decodeRestorableState(with coder: NSCoder) { nashiUnimplemented("UIView.decodeRestorableState(with:)") }
    open var overrideUserInterfaceStyle: UIUserInterfaceStyle {
        get { ownUserInterfaceStyle }
        set {
            guard newValue != ownUserInterfaceStyle else { return }
            ownUserInterfaceStyle = newValue
            userInterfaceStyleDidChange()
        }
    }
    private var ownUserInterfaceStyle = UIUserInterfaceStyle.unspecified
    // docs/spec/SwiftUI/ViewCore.md, M3. Nothing here mirrors a view's own content.
    open var semanticContentAttribute: UISemanticContentAttribute {
        get { ownSemanticContentAttribute }
        set {
            guard newValue != .forceRightToLeft || keepsDirectionUnderRightToLeft else {
                nashiUnimplemented("UIView.semanticContentAttribute")
            }
            ownSemanticContentAttribute = newValue
        }
    }
    private var ownSemanticContentAttribute = UISemanticContentAttribute.unspecified
    internal var keepsDirectionUnderRightToLeft = false
    // The nearest override above, else the device's appearance.
    internal var effectiveUserInterfaceStyle: UIUserInterfaceStyle {
        if ownUserInterfaceStyle != .unspecified { return ownUserInterfaceStyle }
        if superview == nil, let coveredUserInterfaceStyle { return coveredUserInterfaceStyle }
        return inheritedUserInterfaceStyle
    }
    // A presenter that a full-screen cover takes out of the window keeps its style and level
    // (docs/spec/UIKit/ElevatedLevel.md).
    private var coveredUserInterfaceStyle: UIUserInterfaceStyle?
    private var coveredElevation = false
    internal func removeAsCovered() {
        coveredUserInterfaceStyle = effectiveUserInterfaceStyle
        coveredElevation = isElevated
        removeFromSuperview()
    }
    // docs/spec/UIKit/ElevatedLevel.md: a presented controller and a sheet's card are elevated, and
    // what lies below them in the hierarchy with them.
    internal var isElevated: Bool {
        if let level = ownTraitOverrides.level ?? owningController?.levelForView { return level == .elevated }
        return isElevatedByPlace
    }
    internal var isElevatedByPlace: Bool {
        owningController?.isPresentedElevated == true || superview?.isElevated ?? coveredElevation
    }
    private var ownTraitOverrides = UITraitOverrides()
    public var traitOverrides: UITraitOverrides {
        get { ownTraitOverrides }
        set {
            ownTraitOverrides = newValue
            userInterfaceStyleDidChange()
        }
    }
    // The style and level the app's methods last ran for, and the device's changes seen by then.
    private var appliedUserInterfaceStyle = DeviceAppearance.style
    private var appliedElevation = false
    private var hasUnappliedTraits: Bool {
        effectiveUserInterfaceStyle != appliedUserInterfaceStyle || isElevated != appliedElevation
    }
    private var seenAppearanceChanges = DeviceAppearance.changes
    // A window has no `window` of its own here.
    private var takesStyleCalls: Bool { window != nil || self is UIWindow }
    // After a move: the new superview may bring another style, and a view that enters a window
    // may hold a change that reached it, or missed it, outside one.
    private func refreshStyle(from previous: UIUserInterfaceStyle) {
        let style = effectiveUserInterfaceStyle
        if style != previous || seenAppearanceChanges != DeviceAppearance.changes
            || takesStyleCalls && hasUnappliedTraits {
            userInterfaceStyleDidChange()
        } else if takesStyleCalls {
            for child in subviews { child.refreshStyle(from: child.effectiveUserInterfaceStyle) }
        }
    }
    internal var userInterfaceStyleHandler: (() -> Void)?
    internal var styleTraits: UITraitCollection {
        // The device's traits, with the one content size setting (docs/spec/UIKit/UIFontMetrics.md U7).
        var values = TraitValues.device
        values.userInterfaceStyle = effectiveUserInterfaceStyle
        values.userInterfaceLevel = isElevated ? .elevated : .base
        InterfaceGeometry.apply(&values)
        return UITraitCollection(values: values)
    }
    open var traitCollection: UITraitCollection { styleTraits }
    // Runs when the effective style may have changed: an override or a new superview.
    internal func userInterfaceStyleDidChange() {
        seenAppearanceChanges = DeviceAppearance.changes
        resolveDynamicBackground()
        userInterfaceStyleHandler?()
        redrawForStyle()
        for child in subviews { child.userInterfaceStyleDidChange() }
    }
    // The methods a view gets for a changed appearance (docs/spec/UIKit/UIView.md, "Appearance changes").
    private func redrawForStyle() {
        let style = effectiveUserInterfaceStyle
        // Outside a window the change stays pending.
        guard takesStyleCalls, hasUnappliedTraits else { return }
        appliedUserInterfaceStyle = style
        appliedElevation = isElevated
        if nashiDrawsContent {
            layer.setNeedsDisplay()
            UIView.scheduleDrawing()
        }
        setNeedsLayout()
        tintColorDidChange()
    }
    open func resizableSnapshotView(from rect: CGRect, afterScreenUpdates afterUpdates: Bool, withCapInsets capInsets: UIEdgeInsets) -> UIView? { nashiUnimplemented("UIView.resizableSnapshotView(from:afterScreenUpdates:withCapInsets:)") }
    open func snapshotView(afterScreenUpdates afterUpdates: Bool) -> UIView? { nashiUnimplemented("UIView.snapshotView(afterScreenUpdates:)") }
    @MainActor @preconcurrency open func drawHierarchy(in rect: CGRect, afterScreenUpdates afterUpdates: Bool) -> Bool {
        guard let context = UIGraphicsGetCurrentContext() else {
            nashiUnimplemented("UIView.drawHierarchy(in:afterScreenUpdates:)")
        }
        if afterUpdates { layoutIfNeeded() }
        guard !bounds.isEmpty else { nashiUnimplemented("UIView.drawHierarchy(in:afterScreenUpdates:)") }
        requireStillImages()
        context.saveGState()
        context.translateBy(x: rect.minX, y: rect.minY)
        context.scaleBy(x: rect.width / bounds.width, y: rect.height / bounds.height)
        context.translateBy(x: -bounds.minX, y: -bounds.minY)
        setHierarchyPictureContents(true)
        layer.render(in: context)
        setHierarchyPictureContents(false)
        context.restoreGState()
        return true
    }
    // UIImageView Q36: rendering a layer shows its model values, not the frames on screen.
    // Held for one picture of the screen, then taken back.
    internal func setScreenPictureContents(_ shows: Bool) {
        for child in subviews { child.setScreenPictureContents(shows) }
    }
    // What `drawHierarchy` shows otherwise than a layer's rendering: a secure field leaves its dots out
    // (UIKit/TextInput/look_secure_dots_17). Held for one drawing, then taken back.
    internal func setHierarchyPictureContents(_ draws: Bool) {
        for child in subviews { child.setHierarchyPictureContents(draws) }
    }
    internal func requireStillImages() {
        guard !isHidden else { return }
        if let image = self as? UIImageView, image.showsAnimationFrames {
            nashiUnimplemented("UIImageView animation playback")
        }
        for child in subviews { child.requireStillImages() }
    }
    open func endEditing(_ force: Bool) -> Bool { endsEditing(force) }
    // docs/spec/UIKit/UIImage.md, "Image assets and identification": stored, and in no tree.
    open var accessibilityIdentifier: String?
    open var accessibilityIgnoresInvertColors: Bool {
        get { nashiUnimplemented("UIView.accessibilityIgnoresInvertColors") }
        set { nashiUnimplemented("UIView.accessibilityIgnoresInvertColors") }
    }
    // docs/spec/UIKit/AccessibilityBasics.md: inactive defaults and explicit writes in Q2–Q10, the values
    // under a session in "Under an accessibility client".
    internal static var servesAccessibility = false
    // docs/spec/SwiftUI/Sheet.md, "Under an accessibility client".
    internal static var accessibilityClientArrived = false
    internal static var lastSessionReading: [UInt8]?
    private var writtenIsAccessibilityElement: Bool?
    private var writtenAccessibilityLabel: String??
    private var writtenAccessibilityValue: String??
    private var writtenAccessibilityTraits: UIAccessibilityTraits?
    private var writtenAccessibilityFrame: CGRect?
    internal var accessibilityDefaults: AccessibilityDefaults { AccessibilityDefaults() }
    private var activeAccessibilityDefaults: AccessibilityDefaults {
        UIView.servesAccessibility ? accessibilityDefaults : AccessibilityDefaults()
    }
    /// The elements a view lists in place of being one, as the session's tree reports them.
    internal var listedAccessibilityElements: [ListedAccessibilityElement]? { hostedAccessibilityElements }
    internal var hostedAccessibilityElements: [ListedAccessibilityElement]?
    internal func screenRect(_ rect: CGRect) -> CGRect {
        guard let window = (self as? UIWindow) ?? window else { return .zero }
        return convert(rect, to: window)
            .offsetBy(dx: window.frame.minX - window.bounds.minX, dy: window.frame.minY - window.bounds.minY)
    }
    open override var isAccessibilityElement: Bool {
        get { writtenIsAccessibilityElement ?? activeAccessibilityDefaults.isElement }
        set { writtenIsAccessibilityElement = newValue }
    }
    open override var accessibilityLabel: String? {
        get { if let written = writtenAccessibilityLabel { written } else { activeAccessibilityDefaults.label } }
        set { writtenAccessibilityLabel = .some(newValue) }
    }
    open override var accessibilityValue: String? {
        get { if let written = writtenAccessibilityValue { written } else { activeAccessibilityDefaults.value } }
        set { writtenAccessibilityValue = .some(newValue) }
    }
    open override var accessibilityTraits: UIAccessibilityTraits {
        get { writtenAccessibilityTraits ?? activeAccessibilityDefaults.traits }
        set { writtenAccessibilityTraits = newValue }
    }
    open override var accessibilityFrame: CGRect {
        get { writtenAccessibilityFrame ?? (UIView.servesAccessibility ? screenRect(bounds) : .zero) }
        set { writtenAccessibilityFrame = newValue }
    }
    // What a view that lists elements of its own answers as a container is not specified.
    private func requireNoElements(_ member: String) {
        if listedAccessibilityElements != nil { nashiUnimplemented(member) }
    }
    open override var accessibilityElements: [Any]? {
        get {
            requireNoElements("UIView.accessibilityElements")
            return super.accessibilityElements
        }
        set {
            if newValue != nil {
                requireNoElements("UIView.accessibilityElements")
                wasGivenAccessibilityElements = true
            }
            super.accessibilityElements = newValue
        }
    }
    // docs/spec/UIKit/ObjectAccessibility.md, "A view given a list": the container members answer from the
    // list only while a session serves it.
    private var wasGivenAccessibilityElements = false
    open func accessibilityElementCount() -> Int {
        requireNoElements("UIView.accessibilityElementCount()")
        guard UIView.servesAccessibility else { return 0 }
        return accessibilityElements?.count ?? (wasGivenAccessibilityElements ? NSNotFound : 0)
    }
    open func accessibilityElement(at index: Int) -> Any? {
        requireNoElements("UIView.accessibilityElement(at:)")
        guard UIView.servesAccessibility, let elements = accessibilityElements, elements.indices.contains(index) else {
            return nil
        }
        return elements[index]
    }
    open func index(ofAccessibilityElement element: Any) -> Int {
        requireNoElements("UIView.index(ofAccessibilityElement:)")
        if UIView.servesAccessibility, accessibilityElements?.isEmpty == false {
            nashiUnimplemented("UIView.index(ofAccessibilityElement:) in a written list under a session")
        }
        return NSNotFound
    }
    // NSObject's member (docs/spec/UIKit/ObjectAccessibility.md): a view activates nothing of its own.
    open override func accessibilityActivate() -> Bool { false }
    open var largeContentTitle: String? {
        get { nashiUnimplemented("UIView.largeContentTitle") }
        set { nashiUnimplemented("UIView.largeContentTitle") }
    }
    open var largeContentImage: UIImage? {
        get { nashiUnimplemented("UIView.largeContentImage") }
        set { nashiUnimplemented("UIView.largeContentImage") }
    }
    open var largeContentImageInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIView.largeContentImageInsets") }
        set { nashiUnimplemented("UIView.largeContentImageInsets") }
    }
    open var scalesLargeContentImage: Bool {
        get { nashiUnimplemented("UIView.scalesLargeContentImage") }
        set { nashiUnimplemented("UIView.scalesLargeContentImage") }
    }
    open var showsLargeContentViewer: Bool {
        get { nashiUnimplemented("UIView.showsLargeContentViewer") }
        set { nashiUnimplemented("UIView.showsLargeContentViewer") }
    }
    open class func animate(springDuration duration: TimeInterval = 0.5, bounce: CGFloat = 0.0, initialSpringVelocity: CGFloat = 0.0, delay: TimeInterval = 0.0, options: UIView.AnimationOptions = [], animations: () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(springDuration:bounce:initialSpringVelocity:delay:options:animations:completion:)") }
    open class func transition(with view: UIView, duration: TimeInterval, options: UIView.AnimationOptions = [], animations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.transition(with:duration:options:animations:completion:)") }
    open class func transition(from fromView: UIView, to toView: UIView, duration: TimeInterval, options: UIView.AnimationOptions = [], completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.transition(from:to:duration:options:completion:)") }
    open class func perform(_ animation: UIView.SystemAnimation, on views: [UIView], options: UIView.AnimationOptions = [], animations parallelAnimations: (() -> Void)?, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.perform(_:on:options:animations:completion:)") }
    open class func performWithoutAnimation(_ actionsWithoutAnimation: () -> Void) { nashiUnimplemented("UIView.performWithoutAnimation(_:)") }
    open class func modifyAnimations(withRepeatCount count: CGFloat, autoreverses: Bool, animations: () -> Void) { nashiUnimplemented("UIView.modifyAnimations(withRepeatCount:autoreverses:animations:)") }
    open class var layoutFittingCompressedSize: CGSize { .zero }
    open class var layoutFittingExpandedSize: CGSize { CGSize(width: 10000, height: 10000) }
    // docs/spec/UIKit/UIView.md, default_layout_constants.
    open class var noIntrinsicMetric: CGFloat { -1 }
    open class func setAnimationsEnabled(_ enabled: Bool) { UIView.animationsEnabled = enabled }
    open class var areAnimationsEnabled: Bool { UIView.animationsEnabled }
    open func setNeedsUpdateProperties() { nashiUnimplemented("UIView.setNeedsUpdateProperties()") }
    open func updateProperties() { nashiUnimplemented("UIView.updateProperties()") }
    open func updatePropertiesIfNeeded() { nashiUnimplemented("UIView.updatePropertiesIfNeeded()") }
    open class func animate(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.AnimationOptions = [], animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:delay:options:animations:completion:)") }
    open class func animate(withDuration duration: TimeInterval, animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:animations:completion:)") }
    open class func animate(withDuration duration: TimeInterval, animations: @escaping () -> Void) { nashiUnimplemented("UIView.animate(withDuration:animations:)") }
    open class func animateKeyframes(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.KeyframeAnimationOptions = [], animations: @escaping () -> Void, completion: (@Sendable (Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animateKeyframes(withDuration:delay:options:animations:completion:)") }
    open class func animateKeyframes(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.KeyframeAnimationOptions = [], animations: @escaping () -> Void) async -> Bool { nashiUnimplemented("UIView.animateKeyframes(withDuration:delay:options:animations:)") }
    open class func addKeyframe(withRelativeStartTime frameStartTime: Double, relativeDuration frameDuration: Double, animations: @escaping () -> Void) { nashiUnimplemented("UIView.addKeyframe(withRelativeStartTime:relativeDuration:animations:)") }
    open class func animate(withDuration duration: TimeInterval, delay: TimeInterval, usingSpringWithDamping dampingRatio: CGFloat, initialSpringVelocity velocity: CGFloat, options: UIView.AnimationOptions = [], animations: @escaping () -> Void, completion: ((Bool) -> Void)? = nil) { nashiUnimplemented("UIView.animate(withDuration:delay:usingSpringWithDamping:initialSpringVelocity:options:animations:completion:)") }
    @frozen public struct ContentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let scaleToFill = Self(rawValue: 0)!
        public static let scaleAspectFit = Self(rawValue: 1)!
        public static let scaleAspectFill = Self(rawValue: 2)!
        public static let redraw = Self(rawValue: 3)!
        public static let center = Self(rawValue: 4)!
        public static let top = Self(rawValue: 5)!
        public static let bottom = Self(rawValue: 6)!
        public static let left = Self(rawValue: 7)!
        public static let right = Self(rawValue: 8)!
        public static let topLeft = Self(rawValue: 9)!
        public static let topRight = Self(rawValue: 10)!
        public static let bottomLeft = Self(rawValue: 11)!
        public static let bottomRight = Self(rawValue: 12)!
    }
    @frozen public struct AnimationCurve: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let easeInOut = Self(rawValue: 0)!
        public static let easeIn = Self(rawValue: 1)!
        public static let easeOut = Self(rawValue: 2)!
        public static let linear = Self(rawValue: 3)!
    }
    @frozen public struct AnimationTransition: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let none = Self(rawValue: 0)!
        public static let flipFromLeft = Self(rawValue: 1)!
        public static let flipFromRight = Self(rawValue: 2)!
        public static let curlUp = Self(rawValue: 3)!
        public static let curlDown = Self(rawValue: 4)!
    }
    @frozen public struct SystemAnimation: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init?(rawValue: UInt) { self.rawValue = rawValue }

        public static let delete = Self(rawValue: 0)!
    }
    @frozen public struct TintAdjustmentMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }

        public static let automatic = Self(rawValue: 0)!
        public static let normal = Self(rawValue: 1)!
        public static let dimmed = Self(rawValue: 2)!
    }
    @frozen public struct AnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.AnimationOptions { Self(rawValue: 1) }
        public static var allowUserInteraction: UIView.AnimationOptions { Self(rawValue: 2) }
        public static var beginFromCurrentState: UIView.AnimationOptions { Self(rawValue: 4) }
        public static var `repeat`: UIView.AnimationOptions { Self(rawValue: 8) }
        public static var autoreverse: UIView.AnimationOptions { Self(rawValue: 16) }
        public static var overrideInheritedDuration: UIView.AnimationOptions { Self(rawValue: 32) }
        public static var overrideInheritedCurve: UIView.AnimationOptions { Self(rawValue: 64) }
        public static var allowAnimatedContent: UIView.AnimationOptions { Self(rawValue: 128) }
        public static var showHideTransitionViews: UIView.AnimationOptions { Self(rawValue: 256) }
        public static var overrideInheritedOptions: UIView.AnimationOptions { Self(rawValue: 512) }
        public static var curveEaseInOut: UIView.AnimationOptions { Self(rawValue: 0) }
        public static var curveEaseIn: UIView.AnimationOptions { Self(rawValue: 65536) }
        public static var curveEaseOut: UIView.AnimationOptions { Self(rawValue: 131072) }
        public static var curveLinear: UIView.AnimationOptions { Self(rawValue: 196608) }
        public static var transitionFlipFromLeft: UIView.AnimationOptions { Self(rawValue: 1048576) }
        public static var transitionFlipFromRight: UIView.AnimationOptions { Self(rawValue: 2097152) }
        public static var transitionCurlUp: UIView.AnimationOptions { Self(rawValue: 3145728) }
        public static var transitionCurlDown: UIView.AnimationOptions { Self(rawValue: 4194304) }
        public static var transitionCrossDissolve: UIView.AnimationOptions { Self(rawValue: 5242880) }
        public static var transitionFlipFromTop: UIView.AnimationOptions { Self(rawValue: 6291456) }
        public static var transitionFlipFromBottom: UIView.AnimationOptions { Self(rawValue: 7340032) }
        public static var preferredFramesPerSecond30: UIView.AnimationOptions { Self(rawValue: 117440512) }
        public static var preferredFramesPerSecond60: UIView.AnimationOptions { Self(rawValue: 50331648) }
        public static var flushUpdates: UIView.AnimationOptions { Self(rawValue: 268435456) }
    }
    @frozen public struct KeyframeAnimationOptions: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var layoutSubviews: UIView.KeyframeAnimationOptions { Self(rawValue: 1) }
        public static var allowUserInteraction: UIView.KeyframeAnimationOptions { Self(rawValue: 2) }
        public static var beginFromCurrentState: UIView.KeyframeAnimationOptions { Self(rawValue: 4) }
        public static var `repeat`: UIView.KeyframeAnimationOptions { Self(rawValue: 8) }
        public static var autoreverse: UIView.KeyframeAnimationOptions { Self(rawValue: 16) }
        public static var overrideInheritedDuration: UIView.KeyframeAnimationOptions { Self(rawValue: 32) }
        public static var overrideInheritedOptions: UIView.KeyframeAnimationOptions { Self(rawValue: 512) }
        public static var calculationModeLinear: UIView.KeyframeAnimationOptions { Self(rawValue: 0) }
        public static var calculationModeDiscrete: UIView.KeyframeAnimationOptions { Self(rawValue: 1024) }
        public static var calculationModePaced: UIView.KeyframeAnimationOptions { Self(rawValue: 2048) }
        public static var calculationModeCubic: UIView.KeyframeAnimationOptions { Self(rawValue: 3072) }
        public static var calculationModeCubicPaced: UIView.KeyframeAnimationOptions { Self(rawValue: 4096) }
    }
    @frozen public struct AutoresizingMask: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt
        public init(rawValue: UInt) { self.rawValue = rawValue }
        public static var flexibleLeftMargin: UIView.AutoresizingMask { Self(rawValue: 1) }
        public static var flexibleWidth: UIView.AutoresizingMask { Self(rawValue: 2) }
        public static var flexibleRightMargin: UIView.AutoresizingMask { Self(rawValue: 4) }
        public static var flexibleTopMargin: UIView.AutoresizingMask { Self(rawValue: 8) }
        public static var flexibleHeight: UIView.AutoresizingMask { Self(rawValue: 16) }
        public static var flexibleBottomMargin: UIView.AutoresizingMask { Self(rawValue: 32) }
    }
    public enum Invalidations {
        public struct Configuration {
            public init() { nashiUnimplemented("UIView.Invalidations.Configuration.init()") }
        }
        public struct Constraints {
            public init() { nashiUnimplemented("UIView.Invalidations.Constraints.init()") }
        }
        public struct Display {
            public init() { nashiUnimplemented("UIView.Invalidations.Display.init()") }
        }
        public struct IntrinsicContentSize {
            public init() { nashiUnimplemented("UIView.Invalidations.IntrinsicContentSize.init()") }
        }
        public struct Layout {
            public init() { nashiUnimplemented("UIView.Invalidations.Layout.init()") }
        }
        public struct Properties {
            public init() { nashiUnimplemented("UIView.Invalidations.Properties.init()") }
        }
    }
    public struct LayoutRegion: Hashable {
        public enum AdaptivityAxis: Hashable { case horizontal, vertical }
        public static func margins(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.margins(cornerAdaptation:)") }
        public static func readableContent(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.readableContent(cornerAdaptation:)") }
        public static func safeArea(cornerAdaptation: AdaptivityAxis? = nil) -> LayoutRegion { nashiUnimplemented("UIView.LayoutRegion.safeArea(cornerAdaptation:)") }
    }
}

@MainActor
// What a commit lays out and draws (docs/spec/QuartzCore/CATransaction.md).
extension UIView {
    internal static func scheduleDrawing() { CATransaction.nashiNeedsCommit() }
    private var isDisplayable: Bool { !isHidden && alpha > 0 }
    fileprivate var hasPendingDrawing: Bool {
        guard isDisplayable else { return false }
        return nashiDrawsContent && layer.needsDisplay() || subviews.contains { $0.hasPendingDrawing }
    }
    // Preorder with the frontmost sibling first, for layout as for drawing (DrawRect Q16).
    fileprivate static func layOutCommitted(_ layer: CALayer, repeating: Bool = false) {
        if let view = layer.backingView as? UIView, !(repeating && view.nashiLaysOutPerTurn) {
            view.layoutOwnViewIfNeeded()
        } else if layer.backingView == nil {
            layer.nashiCommitLayout()
        }
        for child in (layer.sublayers ?? []).reversed() { layOutCommitted(child, repeating: repeating) }
    }
    fileprivate static func hasUncommittedLayout(_ layer: CALayer) -> Bool {
        layer.nashiNeedsLayout && (layer.backingView as? UIView)?.nashiLaysOutPerTurn != true
            || (layer.sublayers ?? []).contains(where: hasUncommittedLayout)
    }
    fileprivate static func displayCommitted(_ layer: CALayer) {
        if let view = layer.backingView as? UIView {
            guard view.isDisplayable else { return }
            // A view's own layer class draws without draw(_:) (view_drawing_layer_class_flush).
            if (view.nashiDrawsContent || type(of: layer) != CALayer.self) && layer.needsDisplay() {
                layer.nashiCommitDisplay()
                layer.nashiContentsShown = true
            }
        } else {
            guard !layer.isHidden && layer.opacity > 0 else { return }
            if layer.needsDisplay() { layer.nashiCommitDisplay() }
        }
        for child in (layer.sublayers ?? []).reversed() { displayCommitted(child) }
    }
}

@objc(UIWindow)
open class UIWindow: UIView {
    // FirstAppInventory: window levels are declaration-only until their area implements them.
    @frozen public struct Level: RawRepresentable, Comparable, Hashable, Sendable, BitwiseCopyable {
        private let storage: CGFloat
        public init(rawValue: CGFloat) { nashiUnimplemented("UIWindow.Level.init(rawValue:)") }
        public init(_ rawValue: CGFloat) { nashiUnimplemented("UIWindow.Level.init(_:)") }
        public var rawValue: CGFloat { nashiUnimplemented("UIWindow.Level.rawValue") }
        public static var normal: Level { nashiUnimplemented("UIWindow.Level.normal") }
        public static var statusBar: Level { nashiUnimplemented("UIWindow.Level.statusBar") }
        public static var alert: Level { nashiUnimplemented("UIWindow.Level.alert") }
        public static func < (lhs: Level, rhs: Level) -> Bool { nashiUnimplemented("UIWindow.Level.<") }
    }

    @MainActor @preconcurrency open var windowLevel: Level {
        get { nashiUnimplemented("UIWindow.windowLevel") }
        set { nashiUnimplemented("UIWindow.windowLevel") }
    }

    internal private(set) static weak var keyWindow: UIWindow? { didSet { updateKeyboard() } }
    // The software keyboard is up while the key window's first responder takes text input.
    private static var keyboardIsUp = false
    fileprivate static func updateKeyboard() {
        let up = keyWindow?.focusedResponder is any UIKeyInput
        guard up != keyboardIsUp else { return }
        keyboardIsUp = up
        NotificationCenter.default.post(name: NSNotification.Name("NashiKeyboardDidChange"), object: nil)
    }
    private var hiddenWhileKey = false
    private struct Shown { weak var window: UIWindow? }
    // Back to front: the window shown last is last.
    private static var shownWindows: [Shown] = []
    // Ends a commit whose layouts always leave a mark. No recording gives the
    // number: the recorded cases need ten repeats (layout_marking_itself_ten_times).
    private static let layoutRepeatLimit = 100
    /// The session's live stream looks at the picture again after a commit.
    internal static var sessionDidCommit: (() -> Void)?
    private static func commitShownWindows() {
        defer { sessionDidCommit?() }
        layOutPendingAppearances()
        for window in shownWindows.compactMap(\.window) where !window.isHidden {
            if !window.retainedRootAppearances.isEmpty { window.layoutIfNeeded() }
            // A mark made while laying out is carried out before anything is drawn
            // (layout_marking_itself_repeat, view_layout_marking_view_repeat).
            layOutCommitted(window.layer)
            // A mark that outlasts the repeats waits for the next turn.
            var repeats = 0
            while repeats < layoutRepeatLimit && hasUncommittedLayout(window.layer) {
                layOutCommitted(window.layer, repeating: true)
                repeats += 1
            }
            displayCommitted(window.layer)
        }
    }
    // A tap on the screen goes to the frontmost shown window that it hits.
    // The view a point of the screen hits in the frontmost shown window that has one there.
    internal static func hitView(onScreenAt point: CGPoint) -> UIView? {
        for window in shownWindows.reversed().compactMap(\.window) where !window.isHidden {
            let local = CGPoint(x: point.x - window.frame.minX, y: point.y - window.frame.minY)
            if let view = window.hitTest(local, with: nil) { return view }
        }
        return nil
    }
    internal static func receiver(of point: CGPoint, for touch: UITouch, with event: UIEvent) -> Bool {
        for window in shownWindows.reversed().compactMap(\.window) where !window.isHidden {
            touch.position = CGPoint(x: point.x - window.frame.minX, y: point.y - window.frame.minY)
            touch.hitWindow = window
            if window.hitTest(touch.position, with: event) != nil { return true }
        }
        return false
    }
    internal weak var focusedResponder: UIResponder? {
        didSet {
            if oldValue !== focusedResponder {
                oldValue?.focusDidChange()
                focusedResponder?.focusDidChange()
            }
            Self.updateKeyboard()
        }
    }
    private var controller: UIViewController?
    private var presentedController: UIViewController?
    private var presentationContainer: UIView?
    private var contentContainer: UIView?
    private var appearancePending = false
    fileprivate var hasEstablishedSafeArea = false
    private var presentationGeneration = 0
    private var disappearingRoots: [UIViewController] = []
    private var nestedRootAppearances: [UIViewController] = []
    private var preparingRoot: UIViewController?
    private var loadingRoot: UIViewController?
    private var retainedRootAppearances: [UIViewController] = []
    private var laidOutRetainedRoots: [UIViewController] = []
    private var appearanceReady = false
    private var appearanceLaidOut = false
    private var layingOutAppearance = false
    private var completingAppearance = false
    private var deliveringDidAppear = false
    private var deliveredDidLayout = false
    private var removingRoot = false
    private var departedRoots: [UIViewController] = []
    private static weak var resigningWindow: UIWindow?
    private struct DisplacedPresentation {
        let root: UIViewController
        let container: UIView?
        var completion: (() -> Void)?
        var removing = false
    }
    private var displacedPresentations: [DisplacedPresentation] = []

    public convenience init() { self.init(frame: UIScreen.main.bounds) }
    @objc(initWithWindowScene:)
    public convenience init(windowScene: UIWindowScene) {
        self.init(frame: windowScene.screen.bounds)
        associateWindowScene(windowScene)
    }

    private weak var associatedScene: UIWindowScene?
    open var windowScene: UIWindowScene? {
        get { associatedScene }
        set { associateWindowScene(newValue) }
    }

    internal func associateWindowScene(_ scene: UIWindowScene?) {
        guard associatedScene !== scene else { return }
        let previousScene = associatedScene
        previousScene?.removeWindow(self)
        associatedScene = scene
        scene?.addWindow(self)
        if Self.keyWindow === self {
            Self.keyWindow = nil
            resignKey()
            if Self.keyWindow == nil { previousScene?.restoreKeyWindow() }
        }
    }

    @MainActor @preconcurrency open override var frame: CGRect {
        get { super.frame }
        set {
            let previousSize = bounds.size
            super.frame = newValue
            guard bounds.size != previousSize, presentedController != nil else { return }
            RunLoop.main.perform { [weak self] in
                MainActor.assumeIsolated { self?.layoutIfNeeded() }
            }
        }
    }

    open var rootViewController: UIViewController? {
        get { controller }
        set {
            guard controller !== newValue else { return }
            newValue?.leavePresentationLevel()
            InterfaceGeometry.window(self, willTake: newValue)
            let previous = presentedController
            // Q17: replacing the root during its initial superview attachment
            // leaves the attachment and its appearance in progress.
            if let previous, previous === preparingRoot {
                if previous !== loadingRoot { retainedRootAppearances.append(previous) }
                presentationContainer = nil
                contentContainer = nil
                presentedController = nil
                appearancePending = false
                appearanceReady = false
                presentationGeneration += 1
                controller = newValue
                if !isHidden {
                    if newValue != nil {
                        presentRoot()
                    } else {
                        addEmptyPresentationContainer()
                    }
                }
                if isHidden || newValue == nil { scheduleRootCompletion() }
                return
            }
            let interrupted = appearancePending && previous?.viewIfLoaded?.window === self
            appearancePending = false
            appearanceReady = false
            presentedController = nil
            presentationGeneration += 1
            let generation = presentationGeneration
            if let previous {
                if previous.hasPresentationInProgress {
                    // A17: this presentation finishes alongside the replacement's appearance.
                    displacedPresentations.append(DisplacedPresentation(root: previous, container: presentationContainer))
                    presentationContainer = nil
                    contentContainer = nil
                    previous.viewIfLoaded?.removeFromSuperview()
                } else {
                    removeRoot(previous, interrupted: interrupted, generation: generation)
                }
            } else if removingRoot, newValue == nil, !isHidden {
                addEmptyPresentationContainer()
            }
            appearancePending = false
            presentedController = nil
            controller = newValue
            if !isHidden, newValue != nil {
                presentRoot()
            } else if previous != nil || !displacedPresentations.isEmpty {
                scheduleRootCompletion()
            }
        }
    }
    private func addEmptyPresentationContainer() {
        let outer = WindowPresentationView(frame: bounds)
        presentationContainer = outer
        addSubview(outer)
    }
    // Q17: during the removal the old containers are no longer the window's
    // presentation, so a root assigned by a callback gets containers of its own.
    private func removeRoot(_ previous: UIViewController, interrupted: Bool, generation: Int) {
        let wasRemoving = removingRoot
        removingRoot = true
        defer { removingRoot = wasRemoving }
        let wasSource = previous.rootPresentationWindow === self
        previous.dismissPresentationsForRootReplacement()
        if interrupted { previous.forwardIsAppearing(false) }
        let outer = presentationContainer
        let inner = contentContainer
        presentationContainer = nil
        contentContainer = nil
        var destination: UIWindow?
        if previous.appeared || interrupted || previous.viewIfLoaded?.window === self {
            previous.forwardWillDisappear(false)
            if wasSource { destination = previous.rootPresentationWindow }
            if let destination, destination !== self {
                destination.abandonAppearance(of: previous)
                departedRoots.append(previous)
            } else {
                disappearingRoots.append(previous)
            }
        }
        if presentedController !== previous {
            previous.viewIfLoaded?.removeFromSuperview()
        }
        // A nested assignment installed its own root: both attachments survive,
        // and the outer assignment finishes last (A15).
        if presentationGeneration != generation, let nested = presentedController, appearancePending {
            nestedRootAppearances.append(nested)
        }
        // A hidden window keeps no container for a root it no longer presents.
        if isHidden {
            outer?.removeFromSuperview()
            presentationContainer = nil
            contentContainer = nil
        } else {
            presentationContainer = outer
            contentContainer = inner
        }
    }
    private func abandonAppearance(of root: UIViewController) {
        guard presentedController === root else { return }
        appearancePending = false
        appearanceReady = false
        // This window's own outgoing roots no longer have an appearance to finish them.
        scheduleRootCompletion()
    }
    open var screen: UIScreen = .main
    open var isKeyWindow: Bool { Self.keyWindow === self }
    open var canBecomeKey: Bool { /* D20: eligible unless overridden. */ true }
    open override var isHidden: Bool {
        get { super.isHidden }
        set {
            let changed = super.isHidden != newValue
            super.isHidden = newValue
            guard changed else { return }
            if newValue {
                if isKeyWindow {
                    if let previous = Self.resigningWindow, previous.windowScene === windowScene,
                       previous !== self, !previous.isHidden, previous.canBecomeKey {
                        previous.makeKey()
                        return
                    }
                    Self.keyWindow = nil
                    hiddenWhileKey = true
                    resignKey()
                    if Self.keyWindow == nil {
                        windowScene?.restoreKeyWindow()
                    }
                }
            } else {
                windowScene?.rememberShownWindow(self)
                Self.shownWindows.removeAll { $0.window == nil || $0.window === self }
                Self.shownWindows.append(Shown(window: self))
                hasEstablishedSafeArea = true
                refreshRetainedSafeAreaInsets()
                presentRoot()
                CATransaction.nashiCommitTrees = { MainActor.assumeIsolated { UIWindow.commitShownWindows() } }
                CATransaction.nashiNeedsCommit()
                if !isHidden, Self.keyWindow == nil, hiddenWhileKey { makeKey() }
            }
        }
    }
    private let windowResponder = WindowResponder()
    open override var next: UIResponder? { windowScene ?? windowResponder }
    // TouchEvents O1: the view and the recognizers of a touch are settled before the event is sent.
    internal func beginTouch(_ touch: UITouch, with event: UIEvent) {
        guard let hit = hitTest(touch.position, with: event),
              hit.isMultipleTouchEnabled || !event.others.contains(where: { $0.view === hit }) else { return }
        touch.hitView = hit
        var candidates: [UIGestureRecognizer] = []
        var cursor: UIView? = hit
        while let view = cursor {
            candidates.append(contentsOf: view.gestureRecognizers ?? [])
            cursor = view.superview
        }
        touch.recognizers = candidates.filter { rec in
            rec.isEnabled && (rec.delegate?.gestureRecognizer?(rec, shouldReceive: event) ?? true)
                && (rec.delegate?.gestureRecognizer?(rec, shouldReceive: touch) ?? true)
                // A recognizer follows one finger.
                && !event.others.contains { $0 === rec.activeTouch }
        }
        for rec in touch.recognizers ?? [] { rec.activeTouch = touch }
        touch.touchedScroller = sequence(first: hit, next: \.superview).lazy.compactMap { $0 as? UIScrollView }.first
        touch.touchedScroller?.fingerChanged?(.down)
        if canBecomeKey, !isKeyWindow { makeKey() }
    }
    open func sendEvent(_ event: UIEvent) {
        guard let touch = event.touch else { return }
        (touch.view as? UISlider)?.track(touch)
        switch touch.phase {
        case .began:
            guard let hit = touch.view else { return }
            if !(touch.recognizers ?? []).contains(where: { $0.delaysTouchesBegan }) {
                touch.beganDelivered = true
                hit.touchesBegan([touch], with: event)
            }
            forgetRemovedView(of: touch)
        case .moved:
            if !touch.askedToScroll { beginScrolling(touch, with: event) }
            if let scroller = touch.scroller {
                scroller.follow(touch)
                scroller.fingerChanged?(.moved(touch.position))
            } else if touch.beganDelivered {
                touch.view?.touchesMoved([touch], with: event)
            }
        case .cancelled:
            touch.liftFromScroller()
            guard touch.scroller == nil else { touch.hitView = nil; return }
            if touch.beganDelivered { touch.view?.touchesCancelled([touch], with: event) }
            for recognizer in touch.recognizers ?? [] { recognizer.finish(touch) }
            touch.hitView = nil
        case .ended:
            // UIScrollView memo, D-drag5: where a finger lifts moves no content.
            if touch.scroller != nil {
                touch.liftFromScroller()
                touch.hitView = nil
                return
            }
            touch.liftFromScroller()
            forgetRemovedView(of: touch)
            end(touch, with: event)
        default: nashiUnimplemented("UIWindow.sendEvent(_:)")
        }
    }
    // UIScrollView memo, "Dragging": the nearest scroll view that can follow the finger takes it from the content.
    private func beginScrolling(_ touch: UITouch, with event: UIEvent) {
        guard let hit = touch.view else { return }
        let across = abs(touch.position.x - touch.start.x), along = abs(touch.position.y - touch.start.y)
        guard UIScrollView.startsDrag(over: max(across, along)) else { return }
        touch.askedToScroll = true
        var cursor: UIView? = hit
        while let view = cursor {
            if let scroll = view as? UIScrollView, scroll.canScroll(vertically: along >= across),
               !event.others.contains(where: { $0.scroller === scroll }) {
                if touch.beganDelivered && !scroll.touchesShouldCancel(in: hit) { return }
                if touch.touchedScroller !== scroll { touch.liftFromScroller() }
                touch.scroller = scroll
                // D-drag4: the content follows from here; the way here is not made up.
                touch.followed = touch.position
                touch.touchedScroller = scroll
                scroll.fingerChanged?(.scrolling)
                touch.scrollOffset = scroll.contentOffset
                let recognizers = touch.recognizers ?? []
                touch.recognizers = []
                for recognizer in recognizers { recognizer.finish(touch) }
                if touch.beganDelivered {
                    touch.currentPhase = .cancelled
                    hit.touchesCancelled([touch], with: event)
                    touch.currentPhase = .moved
                }
                return
            }
            cursor = view.superview
        }
    }
    // TouchEvents O10: a view that left the window is no longer the touch's view.
    private func forgetRemovedView(of touch: UITouch) {
        if let view = touch.hitView, !holds(view) { touch.hitView = nil }
    }
    private func holds(_ view: UIView) -> Bool { view === self || view.window === self }
    private func end(_ touch: UITouch, with event: UIEvent) {
        let hit = touch.view
        let collected = touch.recognizers ?? []
        var attached: [UITapGestureRecognizer] = []
        for rec in collected {
            if let tap = rec as? UITapGestureRecognizer, tap.isEnabled, tap.view.map(holds) == true {
                attached.append(tap)
            } else {
                rec.finish(touch)
                touch.recognizers?.removeAll { $0 === rec }
            }
        }
        func together(_ rec: UIGestureRecognizer, _ other: UIGestureRecognizer) -> Bool {
            (rec.delegate?.gestureRecognizer?(rec, shouldRecognizeSimultaneouslyWith: other) ?? false)
                || (other.delegate?.gestureRecognizer?(other, shouldRecognizeSimultaneouslyWith: rec) ?? false)
        }
        // TouchEvents O5: the views from the hit view outwards, or from the outermost when all recognize together.
        var byView: [[UITapGestureRecognizer]] = []
        for rec in attached {
            if byView.last?.first?.view === rec.view { byView[byView.count - 1].append(rec) } else { byView.append([rec]) }
        }
        let allTogether = attached.count > 1 && attached.indices.allSatisfy { index in
            attached[(index + 1)...].allSatisfy { together(attached[index], $0) }
        }
        if allTogether { byView.reverse() }
        var willing: [[UITapGestureRecognizer]] = []
        for group in byView {
            willing.append(group.filter { rec in
                // TouchEvents O4: the hit view is asked first, and only for a recognizer that cancels touches.
                let begins = (!rec.cancelsTouchesInView || hit?.gestureRecognizerShouldBegin(rec) ?? true)
                    && (rec.delegate?.gestureRecognizerShouldBegin?(rec) ?? true)
                guard begins else { rec.state = .failed; return false }
                if rec.numberOfTapsRequired > 1 { nashiUnimplemented("UITapGestureRecognizer.numberOfTapsRequired") }
                if rec.numberOfTouchesRequired > 1 { nashiUnimplemented("UITapGestureRecognizer.numberOfTouchesRequired") }
                return rec.numberOfTapsRequired == 1 && rec.numberOfTouchesRequired == 1
            })
        }
        // TouchEvents O6: of one view's recognizers the one added last goes first.
        var pending: [UIGestureRecognizer] = willing.flatMap { allTogether ? $0 : $0.reversed() }
        // D39: failure dependencies are determined anew for each attempt.
        var dependencies: [ObjectIdentifier: [UIGestureRecognizer]] = [:]
        for rec in pending {
            dependencies[ObjectIdentifier(rec)] = pending.filter { other in
                guard other !== rec else { return false }
                let requires = rec.delegate?.gestureRecognizer?(rec, shouldRequireFailureOf: other) ?? false
                let requiredBy = other.delegate?.gestureRecognizer?(other, shouldBeRequiredToFailBy: rec) ?? false
                return requires || requiredBy || rec.requiredRecognizers.contains { $0 === other }
            }
        }
        var winners: [UIGestureRecognizer] = []
        func lose(_ rec: UIGestureRecognizer) {
            rec.state = .failed
            rec.activeTouch = nil
            touch.recognizers?.removeAll { $0 === rec }
        }
        var lost: [UIGestureRecognizer] = []
        while let index = pending.firstIndex(where: { rec in
            let required = dependencies[ObjectIdentifier(rec)] ?? []
            return !required.contains { other in pending.contains { $0 === other } }
        }) {
            let rec = pending.remove(at: index)
            let required = dependencies[ObjectIdentifier(rec)] ?? []
            let blocked = required.contains { other in winners.contains { $0 === other } }
            if !blocked && winners.allSatisfy({ together(rec, $0) }) && rec.isEnabled && rec.activeTouch === touch {
                winners.append(rec)
            } else {
                lose(rec)
                lost.append(rec)
            }
        }
        // A cycle cannot resolve by recognition of any of its members.
        for rec in pending {
            lose(rec)
            lost.append(rec)
        }
        for rec in winners { rec.state = .recognized }
        // A recognizer whose touch an earlier action gave up sends nothing.
        func send(_ rec: UIGestureRecognizer) {
            if rec.activeTouch === touch, rec.state == .recognized { rec.sendActions() }
        }
        func finishAll() { for rec in collected { rec.finish(touch) } }
        let suppressDelayedTouches = !touch.beganDelivered && winners.contains { $0.delaysTouchesBegan }
        if suppressDelayedTouches || winners.contains(where: { $0.cancelsTouchesInView }) {
            // TouchEvents O3, O7: the first action comes before the cancellation, any further one after it.
            winners.first.map(send)
            if touch.beganDelivered {
                touch.currentPhase = .cancelled
                hit?.touchesCancelled([touch], with: event)
            }
            winners.dropFirst().forEach(send)
            touch.hitView = nil
            finishAll()
            return
        }
        winners.forEach(send)
        finishAll()
        if !collected.isEmpty { touch.recognizers = [] }
        var delivery = event
        if !touch.beganDelivered {
            // TouchEvents O9: delayed touches arrive with an event of their own.
            delivery = UIEvent()
            delivery.touch = touch
            delivery.recognizers = collected
            touch.currentPhase = .began
            hit?.touchesBegan([touch], with: delivery)
            touch.currentPhase = .ended
        }
        hit?.touchesEnded([touch], with: delivery)
        // TextInput D12: a tap focuses a field.
        if let field = hit as? UITextField {
            let point = touch.location(in: field)
            if field.bounds.contains(point) {
                let wasFocused = field.isFirstResponder
                _ = field.becomeFirstResponder()
                if wasFocused { field.moveSecureInsertionPoint(to: point) }
            }
        }
    }
    open func makeKeyAndVisible() {
        isHidden = false
        makeKey()
        InterfaceGeometry.setNeedsUpdate()
    }
    open func makeKey() {
        guard canBecomeKey, !isKeyWindow else { return }
        let previous = Self.keyWindow
        Self.keyWindow = self
        hiddenWhileKey = false
        windowScene?.rememberKeyWindow(self)
        let priorResigning = Self.resigningWindow
        Self.resigningWindow = previous
        previous?.resignKey()
        Self.resigningWindow = priorResigning
        becomeKey()
    }
    open func becomeKey() { /* D21: default callback does nothing. */ }
    open func resignKey() { /* D21: default callback does nothing. */ }

    // Q12: the hierarchy contains two intermediate containers.
    private func presentRoot() {
        guard let controller, presentedController !== controller else { return }
        let source = controller.rootPresentationWindow
        let transferring = source != nil && source !== self
        let midAppearance = transferring && controller.isStartingRootAppearance
        let continuingAppearance = midAppearance && source?.completingAppearance == false
        // Transferred before the source delivered didAppear: the destination finishes it.
        let resumingAppearance = midAppearance && source?.completingAppearance == true && source?.deliveringDidAppear == false
        controller.rootPresentationWindow = self
        presentedController = controller
        appearancePending = !continuingAppearance
        appearanceReady = false
        appearanceLaidOut = false
        deliveredDidLayout = false
        presentationGeneration += 1
        let generation = presentationGeneration
        let outer = presentationContainer ?? WindowPresentationView(frame: bounds)
        presentationContainer = outer
        outer.removeFromSuperview()
        guard isPresenting(controller, generation) else { return }
        let viewsBeforeLoading = subviews
        let priorPreparation = preparingRoot
        let priorLoading = loadingRoot
        preparingRoot = controller
        loadingRoot = controller
        defer {
            preparingRoot = priorPreparation
            loadingRoot = priorLoading
        }
        guard let view = controller.view else { return }
        loadingRoot = priorLoading
        guard isPresenting(controller, generation) else {
            // Q17: a root changed while loading leaves an empty presentation container.
            insert(outer, belowViewsAddedSince: viewsBeforeLoading)
            reattachCurrentRoot()
            return
        }
        // Views a loading callback added to the window stay below the root; later ones stay above.
        let viewsAfterLoading = subviews
        let inner = contentContainer ?? WindowPresentationView(frame: outer.bounds)
        contentContainer = inner
        if inner.superview == nil { outer.addSubview(inner) }
        inner.addSubview(view)
        if view.superview === inner {
            outer.frame = bounds
            inner.frame = outer.bounds
            view.frame = inner.bounds
        }
        if !continuingAppearance, !resumingAppearance, controller.rootPresentationWindow === self {
            if transferring { controller.resetRootAppearance() }
            controller.forwardWillAppear(false)
        }
        refreshSafeArea()
        // The outer container must still attach if a callback installed another root.
        insert(outer, belowViewsAddedSince: viewsAfterLoading)
        if transferring { source?.releaseTransferredRoot(controller, continuingAppearance: continuingAppearance) }
        if retainedRootAppearances.contains(where: { $0 === controller }) {
            if presentedController == nil { scheduleRootCompletion() }
            return
        }
        guard isPresenting(controller, generation), appearancePending else { return }
        if controller.rootPresentationWindow !== self && !controller.isStartingRootAppearance {
            appearancePending = false
            return
        }
        appearanceReady = true
        // Two blocks queued together: every pending window lays out before any
        // didAppear, and both precede blocks queued after this presentation.
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                Self.layOutPendingAppearances()
                self?.layoutIfNeeded()
            }
        }
        RunLoop.main.perform { [weak self, weak controller] in
            MainActor.assumeIsolated {
                guard let self, let controller else { return }
                // A window shown during the first block's layout lays out first too.
                Self.layOutPendingAppearances()
                self.finishAppearance(controller, generation)
            }
        }
    }
    // A view's place is relative to views only: the window's own sublayers stay below the root.
    private func insert(_ container: UIView, belowViewsAddedSince earlier: [UIView]) {
        if let added = subviews.first(where: { view in !earlier.contains { $0 === view } }) {
            insertSubview(container, belowSubview: added)
        } else {
            addSubview(container)
        }
    }
    // Windows whose roots are appearing lay out front to back.
    private static func layOutPendingAppearances() {
        for window in shownWindows.reversed().compactMap(\.window)
        where window.appearancePending && window.appearanceReady && !window.appearanceLaidOut {
            window.layoutIfNeeded()
        }
    }
    // A connecting scene's windows appear before it becomes active (SceneLifecycle, "Recorded launch").
    internal static func completePendingAppearances() {
        layOutPendingAppearances()
        for window in shownWindows.compactMap(\.window) {
            guard let root = window.presentedController else { continue }
            window.finishAppearance(root, window.presentationGeneration)
        }
    }
    private func reattachCurrentRoot() {
        guard let outer = presentationContainer, let oldInner = contentContainer,
              let view = presentedController?.viewIfLoaded else { return }
        let inner = WindowPresentationView(frame: outer.bounds)
        contentContainer = inner
        inner.addSubview(view)
        outer.addSubview(inner)
        oldInner.removeFromSuperview()
    }
    private func releaseTransferredRoot(_ root: UIViewController, continuingAppearance: Bool) {
        guard controller === root else { return }
        if !appearancePending {
            presentedController = nil
            scheduleRootCompletion()
        } else if !continuingAppearance {
            // A transfer during attachment lets the destination start the appearance.
            appearancePending = false
            scheduleRootCompletion()
        } else if deliveredDidLayout {
            appearanceLaidOut = false
        }
    }
    // Finishes what no pending root appearance is left to finish.
    private func scheduleRootCompletion() {
        RunLoop.main.perform { [weak self] in
            MainActor.assumeIsolated {
                guard let self, !self.appearancePending else { return }
                self.layoutIfNeeded()
                self.finishNestedAppearances()
                self.finishRootDisappearances()
                let removals = self.beginDisplacedPresentationRemovals()
                self.finishRetainedAppearances()
                for remove in removals { remove() }
            }
        }
    }
    private func resizeRoot() {
        presentationContainer?.frame = bounds
        contentContainer?.frame = presentationContainer?.bounds ?? bounds
        if let view = presentedController?.viewIfLoaded, view.superview === contentContainer {
            view.frame = contentContainer?.bounds ?? bounds
        }
    }
    private func isPresenting(_ controller: UIViewController, _ generation: Int) -> Bool {
        // Q16: hiding the window does not interrupt its first appearance.
        presentedController === controller && presentationGeneration == generation
    }
    private func finishRootDisappearances() {
        let departed = departedRoots
        departedRoots.removeAll()
        for controller in departed {
            controller.sendIsAppearing(false)
            controller.forwardDidAppear(false)
        }
        let previous = disappearingRoots
        disappearingRoots.removeAll()
        for controller in previous { controller.forwardDidDisappear(false) }
    }
    internal func isDisplacedPresentationRoot(_ root: UIViewController?) -> Bool {
        guard let root else { return false }
        return displacedPresentations.contains { $0.root === root }
    }
    internal func deferDisplacedPresentation(_ root: UIViewController?, completion: @escaping () -> Void) -> Bool {
        guard let index = displacedPresentations.firstIndex(where: { $0.root === root }) else { return false }
        displacedPresentations[index].completion = completion
        return true
    }
    private func beginDisplacedPresentationRemovals() -> [() -> Void] {
        let displaced = displacedPresentations.filter { !$0.removing }
        for index in displacedPresentations.indices { displacedPresentations[index].removing = true }
        for entry in displaced { entry.completion?() }
        return displaced.map { entry in
            let removeRoot = entry.root.beginDisplacedRootRemoval(container: entry.container)
            return { [weak self] in
                removeRoot?()
                entry.container?.removeFromSuperview()
                self?.displacedPresentations.removeAll { $0.root === entry.root }
            }
        }
    }

    fileprivate func layoutWindowIfNeeded() {
        guard !layingOutAppearance else { layoutViewHierarchyIfNeeded(); return }
        layingOutAppearance = true
        defer { layingOutAppearance = false }
        var performedAppearanceLayout = false
        while appearancePending, appearanceReady, !appearanceLaidOut, let root = presentedController {
            appearanceLaidOut = true
            layoutAppearance(root)
            performedAppearanceLayout = true
        }
        if !retainedRootAppearances.isEmpty {
            laidOutRetainedRoots.append(contentsOf: layoutRetainedRootAppearances())
            performedAppearanceLayout = true
        }
        if !performedAppearanceLayout { layoutViewHierarchyIfNeeded() }
    }
    private func layoutAppearance(_ controller: UIViewController) {
        refreshSafeArea()
        controller.sendIsAppearing(false)
        controller.viewWillLayoutSubviews()
        layoutViewHierarchyIfNeeded()
        deliveredDidLayout = true
        controller.viewDidLayoutSubviews()
        controller.forwardLayoutDescendants(false, appearing: true)
    }
    private func finishAppearance(_ controller: UIViewController, _ generation: Int) {
        guard appearancePending, appearanceLaidOut, isPresenting(controller, generation) else { return }
        appearancePending = false
        appearanceReady = false
        completingAppearance = true
        defer { completingAppearance = false }
        finishNestedAppearances()
        finishRootDisappearances()
        guard isPresenting(controller, generation) else {
            finishRootDisappearances()
            return
        }
        let removals = beginDisplacedPresentationRemovals()
        if isPresenting(controller, generation) {
            deliveringDidAppear = true
            defer { deliveringDidAppear = false }
            controller.forwardDidAppear(false)
        }
        finishRetainedAppearances()
        for remove in removals { remove() }
    }
    private func finishNestedAppearances() {
        let nested = nestedRootAppearances
        nestedRootAppearances.removeAll()
        for root in nested {
            root.forwardLayoutAppearance(false)
            root.forwardDidAppear(false)
        }
    }
    private func finishRetainedAppearances() {
        let retained = laidOutRetainedRoots
        laidOutRetainedRoots.removeAll()
        for root in retained { root.forwardDidAppear(false) }
    }
    private func layoutRetainedRootAppearances() -> [UIViewController] {
        let retained = Array(retainedRootAppearances.reversed())
        retainedRootAppearances.removeAll()
        for root in retained { root.forwardLayoutAppearance(false) }
        return retained
    }
    open override func layoutSubviews() {
        super.layoutSubviews()
        resizeRoot()
    }
}

@MainActor
internal final class WindowPresentationView: UIView {
    // docs/spec/SwiftUI/Sheet.md, "Drawing": none of these is a layer value of the tree.
    internal var dimsBehindSheet = false { didSet { updateDimming() } }
    // Whether what this dims is itself a sheet.
    internal var coversSheet = false { didSet { updateDimming() } }
    // The frame of a sheet, which a context presentation inside one takes too.
    internal var restsAsSheet = false
    internal var isLowered = false
    internal var isSheetCard = false
    internal override var isElevated: Bool { isSheetCard || super.isElevated }
    internal func cutSheetCorners() {
        layer.nashiCornerCut = Self.smoothCut(radius: 38, atBottom: false)
        layer.nashiScreenCornerCut = Self.smoothCut(radius: 62, atBottom: true)
    }
    static func smoothCut(radius: CGFloat, atBottom: Bool) -> (CGRect) -> (outline: CGPath, corners: [CGRect]) {
        { bounds in
            let path = CGMutablePath()
            path.addContinuousRoundedRect(bounds, corners: atBottom ? [.bottomLeft, .bottomRight] : [.topLeft, .topRight],
                                          radius: radius)
            // A smooth corner reaches 1.528665 radii along each side.
            let side = (1.528665 * radius).rounded(.up)
            let width = min(side, bounds.width), height = min(side, bounds.height)
            let y = atBottom ? bounds.maxY - height : bounds.minY
            return (path, [CGRect(x: bounds.minX, y: y, width: width, height: height),
                           CGRect(x: bounds.maxX - width, y: y, width: width, height: height)])
        }
    }
    internal override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        updateDimming()
    }
    private func updateDimming() {
        let dark = effectiveUserInterfaceStyle == .dark
        // docs/spec/UIKit/ElevatedLevel.md, "Dimming".
        let alpha: CGFloat = coversSheet ? dark ? 0.286 : 0.12 : dark ? 0.48 : 0.2
        layer.nashiBackdropAlpha = dimsBehindSheet ? alpha : 0
    }
}

@MainActor
private final class WindowResponder: UIResponder {
    override var next: UIResponder? { UIApplication.shared }
}

// Nashi-owned Swift ABI entry points for SwiftUI's color scheme and interface level.
@_silgen_name("_NashiIsElevated")
@usableFromInline
@MainActor
internal func nashiIsElevated(_ view: UIView) -> Bool { view.isElevated }

@_silgen_name("_NashiHasDarkStyle")
@usableFromInline
@MainActor
internal func nashiHasDarkStyle(_ view: UIView) -> Bool { view.effectiveUserInterfaceStyle == .dark }

@_silgen_name("_NashiObserveStyle")
@usableFromInline
@MainActor
internal func nashiObserveStyle(_ view: UIView, _ handler: @escaping () -> Void) { view.userInterfaceStyleHandler = handler }

@_silgen_name("_NashiKeepDirection")
@usableFromInline
@MainActor
internal func nashiKeepDirection(_ view: UIView) { view.keepsDirectionUnderRightToLeft = true }

// The keyboard's frame in the screen's coordinates, for SwiftUI's safe area. Its height
// was observed on the 402 by 874 point screen only.
@_silgen_name("_NashiKeyboardFrame")
@usableFromInline
@MainActor
func nashiKeyboardFrame() -> CGRect {
    let screen = UIScreen.main.bounds
    guard screen.width < screen.height else { nashiUnimplemented("UIKeyboard frame in landscape") }
    return CGRect(x: screen.minX, y: screen.maxY - 335, width: screen.width, height: 335)
}

@_silgen_name("_NashiKeyboardIsUp")
@usableFromInline
@MainActor
func nashiKeyboardIsUp() -> Bool { UIWindow.keyWindow?.focusedResponder is any UIKeyInput }
