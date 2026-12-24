// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UINavigationBar)
open class UINavigationBar: UIView {
    internal weak var owner: UINavigationController?
    private var stack: [UINavigationItem] = []
    private let content = NavigationBarContent(frame: .zero)
    private let foreground = UIView(frame: .zero)
    private let backButton = NavigationBackButton(frame: .zero)
    private var titleContainers: [UIView] = []
    private var backTitleContainer: UIView?
    private let backIndicator = NavigationBackIndicator(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
    internal func usesRecordedDarkBackMark() { backIndicator.hasRecordedDarkColor = true }
    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(content)
        content.addSubview(foreground)
        content.addSubview(backButton)
        foreground.isUserInteractionEnabled = false
        backButton.bar = self
        backButton.isHidden = true
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UINavigationBar.init(coder:)") }
    open override func layoutSubviews() {
        content.frame = bounds
        foreground.frame = CGRect(x: 0, y: 0, width: bounds.width, height: min(bounds.height, 54))
        backButton.isHidden = !showsBackButton
        backTitleContainer?.removeFromSuperview()
        backTitleContainer = nil
        let backWidth = layoutBackTitle()
        backButton.frame = CGRect(x: horizontalMargin, y: 0, width: backWidth, height: 44)
        // Where the indicator stands beside a back title is not recorded, nor the shape of such a button.
        backButton.showsShape = showsBackButton && backTitleContainer == nil
        if showsBackButton && backTitleContainer == nil {
            backButton.addSubview(backIndicator)
        } else {
            backIndicator.removeFromSuperview()
        }
        for container in titleContainers { container.removeFromSuperview() }
        titleContainers.removeAll()
        guard let item = topItem else { return }
        if !(item.leftBarButtonItems ?? []).isEmpty || !(item.rightBarButtonItems ?? []).isEmpty {
            nashiUnimplemented("UINavigationBar drawing of bar button items")
        }
        let originalTitle = item.title ?? ""
        let trimmed = originalTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = trimmed.isEmpty && !originalTitle.isEmpty ? "“" + originalTitle + "”" : trimmed
        let largeInline = prefersLargeTitles && stack.count == 1 && item.largeTitleDisplayMode == .inline
        if usesLargeTitle || largeInline { addTitle(title.isEmpty ? " " : title, size: 34, large: true) }
        if !largeInline && !title.isEmpty { addTitle(title, size: 17, large: false) }
    }
    // The oracle records 16-point margins at the pinned screen width,
    // and 20-point margins when the window is wider (N35).
    private var horizontalMargin: CGFloat { bounds.width > UIScreen.main.bounds.width ? 20 : 16 }
    private func layoutBackTitle() -> CGFloat {
        guard showsBackButton, let item = backItem,
              item.backButtonDisplayMode == .default,
              let title = item.backButtonTitle, !title.isEmpty else { return 44 }
        let font = UIFont.navigationFont(ofSize: 17, weight: .medium)
        let measured = (title as NSString).size(withAttributes: [.font: font])
        // The explicit title occupies space beside the indicator. N35 records
        // the combined hit frame, while the label's leading offset is N30.
        let widthPixels = ceil(measured.width * 3)
        let buttonPixels = max(244, widthPixels + 154)
        let width = widthPixels / 3
        let buttonWidth = buttonPixels / 3
        // The leading item and title need the bar's 16-point edge margins
        // and 12-point spacing on either side of the title (N35).
        let inlineTitleWidth = ((topItem?.title ?? "") as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 17, weight: .semibold)]).width
        let titleAndMargins = inlineTitleWidth + 2 * (horizontalMargin + 12)
        guard buttonWidth + titleAndMargins <= bounds.width else { return 44 }
        let extraPixels = buttonPixels - widthPixels - 154
        let x = (103 + ceil(extraPixels / 2)) / 3
        let container = NavigationBarContent(frame: CGRect(x: x, y: 6, width: width, height: 97 / 3))
        container.isUserInteractionEnabled = false
        let label = UILabel(navigationFrame: CGRect(x: 0, y: 6, width: width, height: 61 / 3))
        label.backgroundColor = .clear
        label.text = title
        label.font = font
        label.isUserInteractionEnabled = false
        label.drawsInScreenPicture = true
        container.addSubview(label)
        backButton.addSubview(container)
        backTitleContainer = container
        return buttonWidth
    }
    private var showsBackButton: Bool { backItem != nil && topItem?.hidesBackButton == false }
    private func addTitle(_ title: String, size: CGFloat, large: Bool) {
        let font = UIFont.navigationFont(ofSize: size, weight: large ? .bold : .semibold)
        let firstLine = String(title.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).first ?? "")
        let measured = (firstLine as NSString).size(withAttributes: [.font: font])
        let left: CGFloat = large || !showsBackButton ? horizontalMargin : backButton.frame.maxX + 12
        let width = max(0, min(bounds.width - left - horizontalMargin, ceil(measured.width * 3) / 3))
        let height: CGFloat = large ? 122 / 3 : 62 / 3
        let x = large ? left : max(left, min(bounds.width - horizontalMargin - width, floor((bounds.width - width) * 1.5) / 3))
        let largeY: CGFloat = usesLargeTitle ? 173 / 3 : 5 / 3
        let inlineY: CGFloat = usesLargeTitle ? 80 / 3 : 35 / 3
        let y = large ? largeY : inlineY
        let frame = CGRect(x: x, y: y, width: width, height: height)
        let containerFrame: CGRect
        if large && usesLargeTitle {
            containerFrame = CGRect(x: 0, y: bounds.height - 52, width: bounds.width, height: 52)
        } else if !large && abs(x - (bounds.width - width) / 2) <= CGFloat(1) / 3 {
            containerFrame = CGRect(x: x, y: y, width: bounds.width - 2 * x, height: height)
        } else {
            containerFrame = frame
        }
        let container = NavigationBarContent(frame: containerFrame)
        container.isUserInteractionEnabled = false
        // At rest under a large title the simulator keeps the inline one in a transparent container.
        if !large && usesLargeTitle { container.alpha = 0 }
        let label = UILabel(navigationFrame: frame.offsetBy(dx: -containerFrame.minX, dy: -containerFrame.minY),
                            drawingColor: .label)
        label.isNavigationTitle = true
        label.backgroundColor = .clear
        label.text = title
        label.font = font
        label.isUserInteractionEnabled = false
        container.addSubview(label)
        content.insertSubview(container, belowSubview: foreground)
        titleContainers.append(container)
    }
    open func pushItem(_ item: UINavigationItem, animated: Bool) {
        precondition(owner == nil)
        updateItems(stack + [item])
    }
    @discardableResult
    open func popItem(animated: Bool) -> UINavigationItem? {
        precondition(owner == nil)
        let result = stack.last
        updateItems(Array(stack.dropLast()))
        return result
    }
    open func setItems(_ items: [UINavigationItem]?, animated: Bool) {
        precondition(owner == nil)
        updateItems(items ?? [])
    }
    open var items: [UINavigationItem]? {
        get { stack }
        set { setItems(newValue, animated: false) }
    }
    internal func updateItems(_ items: [UINavigationItem]) {
        for item in stack where item.bar === self { item.bar = nil }
        stack = items
        for item in stack { item.bar = self }
        itemChanged()
    }
    internal func itemChanged() {
        setNeedsLayout()
        owner?.layoutNavigation()
        owner?.viewIfLoaded?.refreshSafeArea()
        if owner?.viewIfLoaded?.window != nil { owner?.scheduleContainerLayout() }
    }
    open var topItem: UINavigationItem? { stack.last }
    open var backItem: UINavigationItem? { stack.dropLast().last }
    open var prefersLargeTitles = false { didSet { itemChanged() } }
    internal var usesLargeTitle: Bool {
        guard prefersLargeTitles, traitCollection.verticalSizeClass != .compact else { return false }
        var large = true
        for (index, item) in stack.enumerated() {
            switch item.largeTitleDisplayMode {
            case .automatic: break
            case .always: large = true
            case .never: large = false
            case .inline: large = index > 0
            default: preconditionFailure("Unknown large title display mode")
            }
        }
        return large
    }
    open var standardAppearance: UINavigationBarAppearance {
        get { nashiUnimplemented("UINavigationBar.standardAppearance") }
        set { nashiUnimplemented("UINavigationBar.standardAppearance") }
    }
    open var compactAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationBar.compactAppearance") }
        set { nashiUnimplemented("UINavigationBar.compactAppearance") }
    }
    open var scrollEdgeAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationBar.scrollEdgeAppearance") }
        set { nashiUnimplemented("UINavigationBar.scrollEdgeAppearance") }
    }
    open var compactScrollEdgeAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationBar.compactScrollEdgeAppearance") }
        set { nashiUnimplemented("UINavigationBar.compactScrollEdgeAppearance") }
    }
    open var barStyle: UIBarStyle {
        get { nashiUnimplemented("UINavigationBar.barStyle") }
        set { nashiUnimplemented("UINavigationBar.barStyle") }
    }
    open var behavioralStyle: UIBehavioralStyle { nashiUnimplemented("UINavigationBar.behavioralStyle") }
    open var preferredBehavioralStyle: UIBehavioralStyle {
        get { nashiUnimplemented("UINavigationBar.preferredBehavioralStyle") }
        set { nashiUnimplemented("UINavigationBar.preferredBehavioralStyle") }
    }
    open func titleVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        nashiUnimplemented("UINavigationBar.titleVerticalPositionAdjustment(for:)")
    }
    open func setTitleVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        nashiUnimplemented("UINavigationBar.setTitleVerticalPositionAdjustment(_:for:)")
    }
    open func backgroundImage(for barMetrics: UIBarMetrics) -> UIImage? {
        nashiUnimplemented("UINavigationBar.backgroundImage(for:)")
    }
    open func setBackgroundImage(_ backgroundImage: UIImage?, for barMetrics: UIBarMetrics) {
        nashiUnimplemented("UINavigationBar.setBackgroundImage(_:for:)")
    }
    open func backgroundImage(for barPosition: UIBarPosition, barMetrics: UIBarMetrics) -> UIImage? {
        nashiUnimplemented("UINavigationBar.backgroundImage(for:barMetrics:)")
    }
    open func setBackgroundImage(_ backgroundImage: UIImage?, for barPosition: UIBarPosition, barMetrics: UIBarMetrics) {
        nashiUnimplemented("UINavigationBar.setBackgroundImage(_:for:barMetrics:)")
    }
    open var isTranslucent: Bool {
        get { nashiUnimplemented("UINavigationBar.isTranslucent") }
        set { nashiUnimplemented("UINavigationBar.isTranslucent") }
    }
    open var currentNSToolbarSection: UINavigationBar.NSToolbarSection { nashiUnimplemented("UINavigationBar.currentNSToolbarSection") }
    open var titleTextAttributes: [NSAttributedString.Key: Any]? {
        get { nashiUnimplemented("UINavigationBar.titleTextAttributes") }
        set { nashiUnimplemented("UINavigationBar.titleTextAttributes") }
    }
    open var largeTitleTextAttributes: [NSAttributedString.Key: Any]? {
        get { nashiUnimplemented("UINavigationBar.largeTitleTextAttributes") }
        set { nashiUnimplemented("UINavigationBar.largeTitleTextAttributes") }
    }
    open var barTintColor: UIColor? {
        get { nashiUnimplemented("UINavigationBar.barTintColor") }
        set { nashiUnimplemented("UINavigationBar.barTintColor") }
    }
    open var backIndicatorImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.backIndicatorImage") }
        set { nashiUnimplemented("UINavigationBar.backIndicatorImage") }
    }
    open var backIndicatorTransitionMaskImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.backIndicatorTransitionMaskImage") }
        set { nashiUnimplemented("UINavigationBar.backIndicatorTransitionMaskImage") }
    }
    open var shadowImage: UIImage? {
        get { nashiUnimplemented("UINavigationBar.shadowImage") }
        set { nashiUnimplemented("UINavigationBar.shadowImage") }
    }

    @frozen public struct NSToolbarSection: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let none = Self(rawValue: 0)!
        public static let sidebar = Self(rawValue: 1)!
        public static let supplementary = Self(rawValue: 2)!
        public static let content = Self(rawValue: 3)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }
}

@MainActor
private final class NavigationBarContent: UIView {}

@MainActor
private final class NavigationBackButton: UIView {
    weak var bar: UINavigationBar?
    var showsShape = false { didSet { updateShape() } }
    private var shape: CALayer?

    override func userInterfaceStyleDidChange() {
        super.userInterfaceStyleDidChange()
        updateShape()
    }

    private func updateShape() {
        shape?.removeFromSuperlayer()
        shape = nil
        guard showsShape else { return }
        let added = nashiMakeBarShapeLayer(bounds, dark: styleTraits.userInterfaceStyle == .dark)
        layer.insertSublayer(added, at: 0)
        shape = added
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard touches.contains(where: { bounds.contains($0.location(in: self)) }) else { return }
        bar?.owner?.popViewController(animated: true)
    }
}

// The fill, round ends, shadow and rim of the shape behind a bar's button and of the search field.
@_silgen_name("_NashiMakeBarShapeLayer")
@usableFromInline
@MainActor internal func nashiMakeBarShapeLayer(_ frame: CGRect, dark: Bool) -> CALayer {
    let shape = CALayer()
    shape.frame = frame
    shape.cornerRadius = frame.height / 2
    // Both fills are recorded (SwiftUI/SystemFont/dark_navigation_bar_points for the dark one).
    let fill = dark ? UIColor(white: 25.0 / 255, alpha: 1)
        : UIColor(red: 251/255, green: 251/255, blue: 1, alpha: 1)
    shape.backgroundColor = fill.cgColor
    nashiSetLayerMaterialEdge(shape)
    return shape
}

// Internal Swift ABI entry point defined in QuartzCore/MaterialEdge.swift.
@_silgen_name("_NashiSetLayerMaterialEdge")
private func nashiSetLayerMaterialEdge(_ layer: CALayer)
