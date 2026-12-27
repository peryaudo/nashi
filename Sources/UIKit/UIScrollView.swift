// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIScrollView.md. What is left out is in
// docs/known-gaps/UIKit/UIScrollView.md.
import Foundation
import CoreGraphics
import NashiUIKitTypes
internal import NashiRuntime

@MainActor
@objc(UIScrollViewDelegate)
public protocol UIScrollViewDelegate: NSObjectProtocol {}

@MainActor
@objc(UIScrollView)
open class UIScrollView: UIView {
    open var refreshControl: UIRefreshControl? {
        didSet {
            guard oldValue !== refreshControl else { return }
            oldValue?.removeFromSuperview()
            if let refreshControl { addSubview(refreshControl) }
        }
    }
    /// Not retained (docs/spec/UIKit/UIScrollView.md, D18).
    open var delegate: (any UIScrollViewDelegate)? {
        get { nashiUnimplemented("UIScrollView.delegate") }
        set { nashiUnimplemented("UIScrollView.delegate") }
    }
    public override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        layer.isOpaque = true
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIScrollView.init(coder:)") }

    private var opaque = true
    open override var isOpaque: Bool {
        get { opaque }
        set {
            opaque = newValue
            updateLayerOpacity()
        }
    }
    internal override func backgroundColorDidChange() {
        updateLayerOpacity()
    }
    private func updateLayerOpacity() {
        layer.isOpaque = opaque && backgroundColor == nil
    }
    open var contentSize: CGSize = .zero {
        didSet {
            updateAdjustedInset(clampOffset: oldValue != contentSize, translateOffset: true)
        }
    }
    open var contentOffset: CGPoint {
        get { bounds.origin }
        set {
            precondition(newValue.x.isFinite && newValue.y.isFinite)
            let scale = UIScreen.main.scale
            func aligned(_ value: CGFloat) -> CGFloat {
                let integral = value.rounded(.down)
                let pixels = (value - integral) * scale
                return integral + (pixels + 0.5).rounded(.down) / scale
            }
            let alignedOffset = CGPoint(x: aligned(newValue.x), y: aligned(newValue.y))
            guard alignedOffset != contentOffset else { return }
            bounds.origin = alignedOffset
            ensureIndicatorViews()
            layoutIndicators()
        }
    }
    private var indicatorViews: [ScrollIndicatorView] = []
    /// What the indicator frames were last computed from, apart from the content and its insets.
    private var indicatorLayout: (bounds: CGRect, top: CGFloat, bottom: CGFloat, overflows: Bool)?
    private var contentOverflows: Bool {
        let inset = adjustedContentInset
        return contentSize.width + inset.left + inset.right > bounds.width
            || contentSize.height + inset.top + inset.bottom > bounds.height
    }
    internal private(set) var indicatorTopPadding: CGFloat = 0
    internal private(set) var indicatorBottomPadding: CGFloat = 0

    private func ensureIndicatorViews() {
        guard indicatorViews.isEmpty else { return }
        indicatorViews = [ScrollIndicatorView(frame: .zero), ScrollIndicatorView(frame: .zero)]
        for indicator in indicatorViews { addSubview(indicator) }
    }

    internal override func establishInsets(for rect: CGRect, in region: CGRect, excluded: UIEdgeInsets,
                                           indicatorTopExclusion: CGFloat, indicatorBottomExclusion: CGFloat) -> Bool {
        let safeAreaChanged = super.establishInsets(for: rect, in: region, excluded: excluded,
            indicatorTopExclusion: indicatorTopExclusion, indicatorBottomExclusion: indicatorBottomExclusion)
        let oldTopPadding = indicatorTopPadding
        let oldBottomPadding = indicatorBottomPadding
        // S23: the indicator exclusion is independent of the content safe area.
        indicatorTopPadding = min(indicatorTopExclusion, max(0, region.minY + indicatorTopExclusion - rect.minY))
        indicatorBottomPadding = min(indicatorBottomExclusion,
                                     max(0, rect.maxY - region.maxY + indicatorBottomExclusion))
        return safeAreaChanged || oldTopPadding != indicatorTopPadding || oldBottomPadding != indicatorBottomPadding
    }

    internal override func screenGeometryDidChange(viewportSizeChanged: Bool) {
        updateAdjustedInset(clampOffset: viewportSizeChanged, translateOffset: true)
    }

    private func constrainedOffset(_ requested: CGPoint) -> CGPoint {
        let inset = adjustedContentInset
        var offset = requested
        if contentSize.width.isFinite && inset.left.isFinite && inset.right.isFinite {
            offset.x = min(max(offset.x, -inset.left), max(-inset.left, contentSize.width - bounds.width + inset.right))
        }
        if contentSize.height.isFinite && inset.top.isFinite && inset.bottom.isFinite {
            offset.y = min(max(offset.y, -inset.top), max(-inset.top, contentSize.height - bounds.height + inset.bottom))
        }
        return offset
    }
    /// Told of a finger on the scroll view, by the framework that hosts it.
    package var fingerChanged: ((NashiScrollFinger) -> Void)?
    /// The hosting framework's record of the scroll's phases.
    package var scrollPhases: AnyObject?
    /// The way down the content that a finger's drag has last moved it, 1 or -1, and 0 once a list has drawn it.
    package var fingerTravel: CGFloat = 0
    /// Whether a finger that has come this far along one axis drags (memo, D-drag4): 10 points, less
    /// what adding up a straight way's steps may lose.
    package static func startsDrag(over distance: CGFloat) -> Bool { distance > 10 - 0.001 }
    /// The axes along which a finger moves the content; a program's offset is not held to them.
    package var fingerAxes = (horizontal: true, vertical: true)
    internal func canScroll(vertically: Bool) -> Bool {
        guard vertically ? fingerAxes.vertical : fingerAxes.horizontal else { return false }
        let inset = adjustedContentInset
        return vertically ? contentSize.height + inset.top + inset.bottom > bounds.height
            : contentSize.width + inset.left + inset.right > bounds.width
    }
    /// Moves the content with a dragging finger, to the limits of the content and no further.
    internal func follow(_ touch: UITouch) {
        guard let window = touch.window else { return }
        let now = window.convert(touch.position, to: superview)
        let before = window.convert(touch.followed ?? touch.start, to: superview)
        touch.followed = touch.position
        var requested = constrainedOffset(CGPoint(x: touch.scrollOffset.x - (now.x - before.x),
                                                  y: touch.scrollOffset.y - (now.y - before.y)))
        if !fingerAxes.horizontal { requested.x = contentOffset.x }
        if !fingerAxes.vertical { requested.y = contentOffset.y }
        guard requested.x.isFinite && requested.y.isFinite else { return }
        if requested.y != contentOffset.y { fingerTravel = requested.y > contentOffset.y ? 1 : -1 }
        contentOffset = requested
        // A collapsing title moves the offset by more than the pixel it is rounded to.
        touch.scrollOffset = CGPoint(x: abs(contentOffset.x - requested.x) > 1 ? contentOffset.x : requested.x,
                                     y: abs(contentOffset.y - requested.y) > 1 ? contentOffset.y : requested.y)
    }
    open func setContentOffset(_ contentOffset: CGPoint, animated: Bool) {
        self.contentOffset = contentOffset
    }
    internal var safeAreaContentInset: UIEdgeInsets {
        let safe = safeAreaInsets
        let controller = enclosingController
        let isNavigationContent = contentInsetAdjustmentBehavior == .automatic && controller?.navigationController != nil &&
            (controller?.viewIfLoaded === self || superview === controller?.viewIfLoaded)
        let vertical = contentInsetAdjustmentBehavior == .always ||
            (contentInsetAdjustmentBehavior != .never && (contentSize.height > bounds.height || alwaysBounceVertical || isNavigationContent))
        let horizontal = contentInsetAdjustmentBehavior == .always ||
            (contentInsetAdjustmentBehavior != .never && (contentSize.width > bounds.width || alwaysBounceHorizontal))
        return UIEdgeInsets(top: vertical ? safe.top : 0,
                            left: horizontal ? safe.left : 0,
                            bottom: vertical ? safe.bottom : 0,
                            right: horizontal ? safe.right : 0)
    }
    open var adjustedContentInset: UIEdgeInsets {
        let safe = safeAreaContentInset
        return UIEdgeInsets(top: contentInset.top + safe.top,
                            left: contentInset.left + safe.left,
                            bottom: contentInset.bottom + safe.bottom,
                            right: contentInset.right + safe.right)
    }
    private var previousAdjustedInset: UIEdgeInsets = .zero
    /// For an owner that places the offset for a new inset itself, so that the change does not move it again.
    package func adoptAdjustedContentInset() { previousAdjustedInset = adjustedContentInset }
    private func updateAdjustedInset(clampOffset: Bool = false, translateOffset: Bool = false) {
        let adjusted = adjustedContentInset
        let previous = previousAdjustedInset
        let changed = adjusted != previous
        previousAdjustedInset = adjusted
        var offset = contentOffset
        if changed && translateOffset {
            let x = offset.x + previous.left - adjusted.left
            let y = offset.y + previous.top - adjusted.top
            if x.isFinite { offset.x = x }
            if y.isFinite { offset.y = y }
        }
        if clampOffset { offset = constrainedOffset(offset) }
        if offset != contentOffset { contentOffset = offset }
        if changed { adjustedContentInsetDidChange() }
    }
    open var contentInset: UIEdgeInsets = .zero {
        didSet { updateAdjustedInset(clampOffset: oldValue != contentInset) }
    }
    open var contentInsetAdjustmentBehavior: UIScrollView.ContentInsetAdjustmentBehavior = .automatic {
        didSet {
            let never = contentInsetAdjustmentBehavior == .never
            let translate = !never && (contentInsetAdjustmentBehavior == .always || oldValue == .always)
            updateAdjustedInset(clampOffset: never, translateOffset: translate)
        }
    }
    open func adjustedContentInsetDidChange() {} // Default callback, memo D16.
    open override func layoutSubviews() {
        super.layoutSubviews()
        retainSafeAreaInsets()
        let offset = constrainedOffset(contentOffset)
        let clamped = offset != contentOffset
        if clamped { layer.bounds.origin = offset }
        if (indicatorTopPadding > 0 || indicatorBottomPadding > 0)
            && (contentSize.width > bounds.width || contentSize.height > bounds.height) {
            ensureIndicatorViews()
        }
        // S30: content that fits, before and after, keeps the frames it has.
        let kept = indicatorLayout.map { $0.bounds == bounds && $0.top == indicatorTopPadding
            && $0.bottom == indicatorBottomPadding && !$0.overflows } ?? false
        if clamped || !kept || contentOverflows { layoutIndicators() }
    }

    private func layoutIndicators() {
        guard indicatorViews.count == 2 else { return }
        let inset = adjustedContentInset
        let width = bounds.width
        let height = bounds.height
        guard width.isFinite, height.isFinite,
              contentSize.width.isFinite, contentSize.height.isFinite,
              inset.top.isFinite, inset.left.isFinite, inset.bottom.isFinite, inset.right.isFinite else { return }

        indicatorLayout = (bounds, indicatorTopPadding, indicatorBottomPadding, contentOverflows)
        let scale = UIScreen.main.scale
        let bottomPadding = indicatorBottomPadding
        func align(_ value: CGFloat) -> CGFloat {
            (value * scale).rounded() / scale
        }
        // S23: reserve corner clearance for the horizontal track when
        // its safe-area padding does not already provide it.
        func thumb(viewport: CGFloat, extent: CGFloat, leading: CGFloat, trailing: CGFloat,
                   offset: CGFloat, leadingPadding: CGFloat, trailingPadding: CGFloat,
                   vertical: Bool, crossAxisOverflows: Bool) -> (CGFloat, CGFloat) {
            let total = extent + leading + trailing
            let trackStart = 3 + leadingPadding
            let trackEnd = 3 + trailingPadding
            let cornerClearance = vertical ? 0 : max(0, 3 - trailingPadding)
            let track = max(0, viewport - trackStart - trackEnd - cornerClearance)
            let distance = max(0, total - viewport)
            if total < viewport {
                let minimumLength: CGFloat = 7
                // S29: the content's share of the track; the track's margins come off its length.
                let length = max(minimumLength, min(track, total - trackStart - trackEnd))
                let position = min(viewport - trackEnd - length, trackStart + track - minimumLength)
                return (align(offset + position), align(length))
            }
            let length = distance == 0 ? track : max(36, align(track * (viewport / total)))
            let progress = distance > 0 ? min(1, max(0, (offset + leading) / distance)) : 0
            let endClearance = trailingPadding >= 3 && !crossAxisOverflows ? 0 : 3 + 2 / scale
            let position = distance == 0 ? trackStart :
                min(trackStart + (track - length) * progress, trackStart + track - length - endClearance)
            return (align(offset + position), length)
        }

        let offset = contentOffset
        let (y, verticalLength) = thumb(viewport: height, extent: contentSize.height,
            leading: inset.top, trailing: inset.bottom, offset: offset.y,
            leadingPadding: indicatorTopPadding, trailingPadding: bottomPadding, vertical: true,
            crossAxisOverflows: contentSize.width + inset.left + inset.right > width)
        let (x, horizontalLength) = thumb(viewport: width, extent: contentSize.width,
            leading: inset.left, trailing: inset.right, offset: offset.x,
            leadingPadding: bottomPadding, trailingPadding: bottomPadding, vertical: false,
            crossAxisOverflows: contentSize.height + inset.top + inset.bottom > height)
        indicatorViews[0].frame = CGRect(x: offset.x + width - 6, y: y, width: 3, height: verticalLength)
        indicatorViews[1].frame = CGRect(x: x, y: offset.y + height - 6, width: horizontalLength, height: 3)
        for indicator in indicatorViews { indicator.updateThumb() }
    }

    open var isScrollEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isScrollEnabled") }
        set { nashiUnimplemented("UIScrollView.isScrollEnabled") }
    }
    open var isDirectionalLockEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isDirectionalLockEnabled") }
        set { nashiUnimplemented("UIScrollView.isDirectionalLockEnabled") }
    }
    open var isPagingEnabled: Bool {
        get { nashiUnimplemented("UIScrollView.isPagingEnabled") }
        set { nashiUnimplemented("UIScrollView.isPagingEnabled") }
    }
    open var scrollsToTop: Bool {
        get { nashiUnimplemented("UIScrollView.scrollsToTop") }
        set { nashiUnimplemented("UIScrollView.scrollsToTop") }
    }
    open var bounces: Bool = true
    open var bouncesHorizontally: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesHorizontally") }
        set { nashiUnimplemented("UIScrollView.bouncesHorizontally") }
    }
    open var bouncesVertically: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesVertically") }
        set { nashiUnimplemented("UIScrollView.bouncesVertically") }
    }
    open var alwaysBounceVertical: Bool = false { didSet { updateAdjustedInset(translateOffset: true) } }
    open var alwaysBounceHorizontal: Bool = false { didSet { updateAdjustedInset(translateOffset: true) } }
    open var isTracking: Bool { nashiUnimplemented("UIScrollView.isTracking") }
    open var isDragging: Bool { nashiUnimplemented("UIScrollView.isDragging") }
    open var isDecelerating: Bool { nashiUnimplemented("UIScrollView.isDecelerating") }
    open var isScrollAnimating: Bool { nashiUnimplemented("UIScrollView.isScrollAnimating") }
    open func stopScrollingAndZooming() { nashiUnimplemented("UIScrollView.stopScrollingAndZooming()") }
    open var decelerationRate: UIScrollView.DecelerationRate {
        get { nashiUnimplemented("UIScrollView.decelerationRate") }
        set { nashiUnimplemented("UIScrollView.decelerationRate") }
    }
    open var indicatorStyle: UIScrollView.IndicatorStyle {
        get { nashiUnimplemented("UIScrollView.indicatorStyle") }
        set { nashiUnimplemented("UIScrollView.indicatorStyle") }
    }
    open var showsHorizontalScrollIndicator: Bool {
        get { nashiUnimplemented("UIScrollView.showsHorizontalScrollIndicator") }
        set { nashiUnimplemented("UIScrollView.showsHorizontalScrollIndicator") }
    }
    open var showsVerticalScrollIndicator: Bool {
        get { nashiUnimplemented("UIScrollView.showsVerticalScrollIndicator") }
        set { nashiUnimplemented("UIScrollView.showsVerticalScrollIndicator") }
    }
    open var horizontalScrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.horizontalScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.horizontalScrollIndicatorInsets") }
    }
    open var verticalScrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.verticalScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.verticalScrollIndicatorInsets") }
    }
    open var automaticallyAdjustsScrollIndicatorInsets: Bool {
        get { nashiUnimplemented("UIScrollView.automaticallyAdjustsScrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.automaticallyAdjustsScrollIndicatorInsets") }
    }
    open func flashScrollIndicators() { nashiUnimplemented("UIScrollView.flashScrollIndicators()") }
    open func withScrollIndicatorsShown(forContentOffsetChanges changes: () -> Void) { nashiUnimplemented("UIScrollView.withScrollIndicatorsShown(forContentOffsetChanges:)") }
    open func scrollRectToVisible(_ rect: CGRect, animated: Bool) { nashiUnimplemented("UIScrollView.scrollRectToVisible(_:animated:)") }
    open var directionalPressGestureRecognizer: UIGestureRecognizer { nashiUnimplemented("UIScrollView.directionalPressGestureRecognizer") }
    open func touchesShouldBegin(_ touches: Set<UITouch>, with event: UIEvent?, in view: UIView) -> Bool { nashiUnimplemented("UIScrollView.touchesShouldBegin(_:with:in:)") }
    open func touchesShouldCancel(in view: UIView) -> Bool { !(view is UIControl) }
    open var canCancelContentTouches: Bool {
        get { nashiUnimplemented("UIScrollView.canCancelContentTouches") }
        set { nashiUnimplemented("UIScrollView.canCancelContentTouches") }
    }
    open var delaysContentTouches: Bool {
        get { nashiUnimplemented("UIScrollView.delaysContentTouches") }
        set { nashiUnimplemented("UIScrollView.delaysContentTouches") }
    }
    open func zoom(to rect: CGRect, animated: Bool) { nashiUnimplemented("UIScrollView.zoom(to:animated:)") }
    open var zoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.zoomScale") }
        set { nashiUnimplemented("UIScrollView.zoomScale") }
    }
    open func setZoomScale(_ scale: CGFloat, animated: Bool) { nashiUnimplemented("UIScrollView.setZoomScale(_:animated:)") }
    open var maximumZoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.maximumZoomScale") }
        set { nashiUnimplemented("UIScrollView.maximumZoomScale") }
    }
    open var minimumZoomScale: CGFloat {
        get { nashiUnimplemented("UIScrollView.minimumZoomScale") }
        set { nashiUnimplemented("UIScrollView.minimumZoomScale") }
    }
    open var isZoomBouncing: Bool { nashiUnimplemented("UIScrollView.isZoomBouncing") }
    open var isZooming: Bool { nashiUnimplemented("UIScrollView.isZooming") }
    open var isZoomAnimating: Bool { nashiUnimplemented("UIScrollView.isZoomAnimating") }
    open var bouncesZoom: Bool {
        get { nashiUnimplemented("UIScrollView.bouncesZoom") }
        set { nashiUnimplemented("UIScrollView.bouncesZoom") }
    }
    open var keyboardDismissMode: UIScrollView.KeyboardDismissMode {
        get { nashiUnimplemented("UIScrollView.keyboardDismissMode") }
        set { nashiUnimplemented("UIScrollView.keyboardDismissMode") }
    }
    open var indexDisplayMode: UIScrollView.IndexDisplayMode {
        get { nashiUnimplemented("UIScrollView.indexDisplayMode") }
        set { nashiUnimplemented("UIScrollView.indexDisplayMode") }
    }
    open var contentAlignmentPoint: CGPoint {
        get { nashiUnimplemented("UIScrollView.contentAlignmentPoint") }
        set { nashiUnimplemented("UIScrollView.contentAlignmentPoint") }
    }
    open var transfersHorizontalScrollingToParent: Bool {
        get { nashiUnimplemented("UIScrollView.transfersHorizontalScrollingToParent") }
        set { nashiUnimplemented("UIScrollView.transfersHorizontalScrollingToParent") }
    }
    open var transfersVerticalScrollingToParent: Bool {
        get { nashiUnimplemented("UIScrollView.transfersVerticalScrollingToParent") }
        set { nashiUnimplemented("UIScrollView.transfersVerticalScrollingToParent") }
    }
    open var scrollIndicatorInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIScrollView.scrollIndicatorInsets") }
        set { nashiUnimplemented("UIScrollView.scrollIndicatorInsets") }
    }
    open var allowsKeyboardScrolling: Bool {
        get { nashiUnimplemented("UIScrollView.allowsKeyboardScrolling") }
        set { nashiUnimplemented("UIScrollView.allowsKeyboardScrolling") }
    }

    @frozen public struct ContentInsetAdjustmentBehavior: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(value: Int) { rawValue = value }
        public static var automatic: ContentInsetAdjustmentBehavior { ContentInsetAdjustmentBehavior(value: 0) }
        public static var scrollableAxes: ContentInsetAdjustmentBehavior { ContentInsetAdjustmentBehavior(value: 1) }
        public static var never: ContentInsetAdjustmentBehavior { ContentInsetAdjustmentBehavior(value: 2) }
        public static var always: ContentInsetAdjustmentBehavior { ContentInsetAdjustmentBehavior(value: 3) }
    }

    @frozen public struct DecelerationRate: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public init(rawValue: CGFloat) { self.rawValue = rawValue }
        public let rawValue: CGFloat
        public static let normal = Self(rawValue: 0.998)
        public static let fast = Self(rawValue: 0.99)
    }

    @frozen public struct IndicatorStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(value: Int) { rawValue = value }
        public static var `default`: IndicatorStyle { IndicatorStyle(value: 0) }
        public static var black: IndicatorStyle { IndicatorStyle(value: 1) }
        public static var white: IndicatorStyle { IndicatorStyle(value: 2) }
    }

    @frozen public struct KeyboardDismissMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(value: Int) { rawValue = value }
        public static var none: KeyboardDismissMode { KeyboardDismissMode(value: 0) }
        public static var onDrag: KeyboardDismissMode { KeyboardDismissMode(value: 1) }
        public static var interactive: KeyboardDismissMode { KeyboardDismissMode(value: 2) }
        public static var onDragWithAccessory: KeyboardDismissMode { KeyboardDismissMode(value: 3) }
        public static var interactiveWithAccessory: KeyboardDismissMode { KeyboardDismissMode(value: 4) }
    }

    @frozen public struct IndexDisplayMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int
        public init?(rawValue: Int) { self.rawValue = rawValue }
        private init(value: Int) { rawValue = value }
        public static var automatic: IndexDisplayMode { IndexDisplayMode(value: 0) }
        public static var alwaysHidden: IndexDisplayMode { IndexDisplayMode(value: 1) }
    }
}

/// What a finger does to a scroll view; `moved` carries its place in the window.
package enum NashiScrollFinger {
    case down
    case scrolling
    case moved(CGPoint)
    case lifted
}

@MainActor
private final class ScrollIndicatorView: UIView {
    private let thumb = UIView()
    override init(frame: CGRect) {
        super.init(frame: frame)
        alpha = 0
        thumb.backgroundColor = UIColor(red: 0, green: 0, blue: 0, alpha: 0.35)
        thumb.layer.cornerRadius = 1.5
        addSubview(thumb)
    }
    required init?(coder: NSCoder) { nashiUnimplemented("ScrollIndicatorView.init(coder:)") }

    func updateThumb() {
        thumb.frame = bounds
    }
}
