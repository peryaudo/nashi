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
    private var labels: [UILabel] = []
    private var backTitleLabel: UILabel?
    public override init(frame: CGRect) {
        super.init(frame: frame)
        addSubview(content)
        content.addSubview(backButton)
        content.addSubview(foreground)
        foreground.isUserInteractionEnabled = false
        backButton.bar = self
        backButton.isHidden = true
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UINavigationBar.init(coder:)") }
    open override func layoutSubviews() {
        content.frame = bounds
        foreground.frame = CGRect(x: 0, y: 0, width: bounds.width, height: min(bounds.height, 54))
        backButton.isHidden = !showsBackButton
        backTitleLabel?.removeFromSuperview()
        backTitleLabel = nil
        let backWidth = layoutBackTitle()
        backButton.frame = CGRect(x: 16, y: 0, width: backWidth, height: 44)
        for label in labels { label.removeFromSuperview() }
        labels.removeAll()
        guard let item = topItem else { return }
        var title = item.title ?? ""
        while let last = title.last, last.isWhitespace { title.removeLast() }
        if usesLargeTitle { addTitle(title.isEmpty ? " " : title, size: 34, large: true) }
        if !title.isEmpty { addTitle(title, size: 17, large: false) }
        content.insertSubview(backButton, belowSubview: foreground)
    }
    private func layoutBackTitle() -> CGFloat {
        guard showsBackButton, let item = backItem,
              item.backButtonDisplayMode == .default,
              let title = item.backButtonTitle, !title.isEmpty else { return 44 }
        let font = UIFont.systemFont(ofSize: 17)
        let measured = (title as NSString).size(withAttributes: [.font: font])
        // The explicit title occupies space beside the indicator. N35 records
        // the combined hit frame, while the label's leading offset is N30.
        let width = max(0, min(bounds.width - 92, ceil(measured.width * 3) / 3))
        let label = UILabel(navigationFrame: CGRect(x: 103 / 3, y: 12, width: width, height: 61 / 3))
        label.backgroundColor = .clear
        label.text = title
        label.font = font
        label.isUserInteractionEnabled = false
        backButton.addSubview(label)
        backTitleLabel = label
        return width + 44 + 16
    }
    private var showsBackButton: Bool { backItem != nil && topItem?.hidesBackButton == false }
    private func addTitle(_ title: String, size: CGFloat, large: Bool) {
        let font = UIFont.systemFont(ofSize: size, weight: large ? .bold : .semibold)
        let measured = (title as NSString).size(withAttributes: [.font: font])
        let left: CGFloat = large || !showsBackButton ? 16 : backButton.frame.maxX + 12
        let width = max(0, min(bounds.width - left - 16, ceil(measured.width * 3) / 3))
        let height: CGFloat = large ? 122 / 3 : 62 / 3
        let x = large ? left : max(left, min(bounds.width - 16 - width, ((bounds.width - width) * 1.5).rounded() / 3))
        let y: CGFloat = large ? 173 / 3 : usesLargeTitle ? 80 / 3 : 35 / 3
        let label = UILabel(navigationFrame: CGRect(x: x, y: y, width: width, height: height))
        label.backgroundColor = .clear
        label.text = title
        label.font = font
        label.isHidden = !large && usesLargeTitle
        label.isUserInteractionEnabled = false
        content.insertSubview(label, belowSubview: foreground)
        labels.append(label)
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
        guard prefersLargeTitles else { return false }
        var large = true
        for (index, item) in stack.enumerated() {
            switch item.largeTitleDisplayMode {
            case .automatic: break
            case .always: large = true
            case .never: large = false
            case .inline: large = index > 0
            default: break
            }
        }
        return large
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
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard touches.contains(where: { bounds.contains($0.location(in: self)) }) else { return }
        bar?.owner?.popViewController(animated: true)
    }
}
