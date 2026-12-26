// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIBarButtonItem.md. What is left out is in
// docs/known-gaps/UIKit/UIBarButtonItem.md.
import Foundation
import CoreGraphics
import NashiUIKitTypes
internal import NashiRuntime

@MainActor
@objc(UIBarItem)
open class UIBarItem: NSObject, @preconcurrency NSCoding {
    @MainActor @preconcurrency public override init() { super.init() }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIBarItem.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIBarItem.encode(with:)") }
    /// What a button item holds and the abstract class does not.
    internal struct ButtonContent {
        var title: String?
        var image: UIImage?
        var landscapeImagePhone: UIImage?
        var imageInsets = UIEdgeInsets.zero
        var landscapeImagePhoneInsets = UIEdgeInsets.zero
        var isEnabled = true
    }
    internal var buttonContent: ButtonContent?
    /// Whether what is assigned as the title or an image is dropped, as a system item does.
    internal var ignoresContent: Bool { false }
    internal func enabledChanged() {}

    // The abstract class answers only the large content size image, its insets and the tag; a
    // message for another accessor ends the process (memo, "Ended the process").
    open var title: String? {
        get { content("title").title }
        set { update("setTitle:") { if !ignoresContent { $0.title = newValue } } }
    }
    open var image: UIImage? {
        get { content("image").image }
        set { update("setImage:") { if !ignoresContent { $0.image = newValue } } }
    }
    open var landscapeImagePhone: UIImage? {
        get { content("landscapeImagePhone").landscapeImagePhone }
        set { update("setLandscapeImagePhone:") { if !ignoresContent { $0.landscapeImagePhone = newValue } } }
    }
    private var storedLargeContentSizeImage: UIImage?
    @objc open var largeContentSizeImage: UIImage? {
        get { storedLargeContentSizeImage }
        set { if !ignoresContent { storedLargeContentSizeImage = newValue } }
    }
    open var imageInsets: UIEdgeInsets {
        get { content("imageInsets").imageInsets }
        set { update("setImageInsets:") { $0.imageInsets = newValue } }
    }
    open var landscapeImagePhoneInsets: UIEdgeInsets {
        get { content("landscapeImagePhoneInsets").landscapeImagePhoneInsets }
        set { update("setLandscapeImagePhoneInsets:") { $0.landscapeImagePhoneInsets = newValue } }
    }
    @objc open var largeContentSizeImageInsets: UIEdgeInsets = .zero
    open var isEnabled: Bool {
        get { content("isEnabled").isEnabled }
        set {
            update("setEnabled:") { $0.isEnabled = newValue }
            enabledChanged()
        }
    }
    @objc open var tag: Int = 0

    private func content(_ selector: String) -> ButtonContent {
        guard let buttonContent else {
            preconditionFailure("-[\(type(of: self)) \(selector)]: unrecognized selector")
        }
        return buttonContent
    }
    private func update(_ selector: String, _ change: (inout ButtonContent) -> Void) {
        var changed = content(selector)
        change(&changed)
        buttonContent = changed
    }
}

@MainActor
@objc(UIBarButtonItem)
open class UIBarButtonItem: UIBarItem {
    /// The system item this was made as; nil for the others.
    private var systemItem: SystemItem?
    private var storedStyle = Style.plain
    private var storedWidth: CGFloat = 0
    private weak var storedTarget: AnyObject?
    private var backgroundAdjustments = MetricsAdjustments()
    private var backButtonBackgroundAdjustments = MetricsAdjustments()
    internal weak var group: UIBarButtonItemGroup?

    @MainActor @preconcurrency public override init() {
        super.init()
        buttonContent = ButtonContent()
    }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIBarButtonItem.init(coder:)") }
    public convenience init(title: String?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        self.init()
        self.title = title
        connect(style: style, target: target, action: action)
    }
    public convenience init(image: UIImage?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        self.init()
        self.image = image
        connect(style: style, target: target, action: action)
    }
    public convenience init(image: UIImage?, landscapeImagePhone: UIImage?, style: UIBarButtonItem.Style, target: Any?,
                            action: Selector?) {
        self.init()
        self.image = image
        self.landscapeImagePhone = landscapeImagePhone
        connect(style: style, target: target, action: action)
    }
    public convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, target: Any?, action: Selector?) {
        self.init()
        become(systemItem)
        connect(style: systemItem == .done ? .done : .plain, target: target, action: action)
    }
    public convenience init(customView: UIView) {
        self.init()
        self.customView = customView
    }

    private func connect(style: Style, target: Any?, action: Selector?) {
        self.style = style
        self.target = target.map { $0 as AnyObject }
        self.action = action
    }
    private func become(_ systemItem: SystemItem) {
        self.systemItem = systemItem
        hidesSharedBackground = systemItem == .flexibleSpace || systemItem == .fixedSpace
    }
    private class func space(_ systemItem: SystemItem) -> Self {
        let item = unsafeDowncast((self as NSObject.Type).init(), to: Self.self)
        item.become(systemItem)
        return item
    }

    open class func fixedSpace(_ width: CGFloat) -> Self {
        let item = space(.fixedSpace)
        item.width = width
        return item
    }
    open class func fixedSpace() -> Self { space(.fixedSpace) }
    open class func flexibleSpace() -> Self { space(.flexibleSpace) }

    // No member that reads a group's customization is declared (docs/known-gaps/UIKit/UIBarButtonItem.md).
    open func creatingOptionalGroup(customizationIdentifier: String,
                                    isInDefaultCustomization: Bool = true) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: [self], representativeItem: nil)
    }
    open func creatingFixedGroup() -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: [self], representativeItem: nil)
    }
    open func creatingMovableGroup(customizationIdentifier: String) -> UIBarButtonItemGroup {
        UIBarButtonItemGroup(barButtonItems: [self], representativeItem: nil)
    }

    internal override var ignoresContent: Bool { systemItem != nil }
    internal override func enabledChanged() { (customView as? UIControl)?.isEnabled = isEnabled }

    // docs/spec/UIKit/ObjectAccessibility.md, "Bar button items": an element that is a button and is named
    // by its title. What a disabled item, a custom view and an item without a title read is not recorded.
    private var writtenIsAccessibilityElement: Bool?
    private var writtenAccessibilityLabel: String??
    private var writtenAccessibilityTraits: UIAccessibilityTraits?
    open override var isAccessibilityElement: Bool {
        get {
            if let writtenIsAccessibilityElement { return writtenIsAccessibilityElement }
            if customView != nil { nashiUnimplemented("UIBarButtonItem.isAccessibilityElement with a custom view") }
            return true
        }
        set { writtenIsAccessibilityElement = newValue }
    }
    open override var accessibilityLabel: String? {
        get {
            if let writtenAccessibilityLabel { return writtenAccessibilityLabel }
            if customView != nil || systemItem != nil || (title == nil && image != nil) {
                nashiUnimplemented("UIBarButtonItem.accessibilityLabel of an item without a title")
            }
            return title
        }
        set { writtenAccessibilityLabel = .some(newValue) }
    }
    open override var accessibilityTraits: UIAccessibilityTraits {
        get {
            if let writtenAccessibilityTraits { return writtenAccessibilityTraits }
            if customView != nil || !isEnabled {
                nashiUnimplemented("UIBarButtonItem.accessibilityTraits of a disabled or custom view item")
            }
            return .button
        }
        set { writtenAccessibilityTraits = newValue }
    }

    // The selectors of the inherited accessors, which a button item answers and UIBarItem does not.
    @objc private var selectorTitle: String? {
        @objc(title) get { title }
        @objc(setTitle:) set { title = newValue }
    }
    @objc private var selectorImage: UIImage? {
        @objc(image) get { image }
        @objc(setImage:) set { image = newValue }
    }
    @objc private var selectorLandscapeImagePhone: UIImage? {
        @objc(landscapeImagePhone) get { landscapeImagePhone }
        @objc(setLandscapeImagePhone:) set { landscapeImagePhone = newValue }
    }
    @objc private var selectorImageInsets: UIEdgeInsets {
        @objc(imageInsets) get { imageInsets }
        @objc(setImageInsets:) set { imageInsets = newValue }
    }
    @objc private var selectorLandscapeImagePhoneInsets: UIEdgeInsets {
        @objc(landscapeImagePhoneInsets) get { landscapeImagePhoneInsets }
        @objc(setLandscapeImagePhoneInsets:) set { landscapeImagePhoneInsets = newValue }
    }
    @objc private var selectorIsEnabled: Bool {
        @objc(isEnabled) get { isEnabled }
        @objc(setEnabled:) set { isEnabled = newValue }
    }

    open var customView: UIView? {
        didSet { (customView as? UIControl)?.isEnabled = isEnabled }
    }
    open var changesSelectionAsPrimaryAction = false
    open var action: Selector?
    open var target: AnyObject? {
        get { storedTarget }
        set { storedTarget = newValue }
    }
    open var style: UIBarButtonItem.Style {
        get { storedStyle }
        set { storedStyle = newValue == .bordered ? .plain : newValue }
    }
    open var tintColor: UIColor?
    open var isHidden = false
    open var isSelected = false
    open var width: CGFloat {
        get { storedWidth }
        set { if systemItem == nil || systemItem == .fixedSpace { storedWidth = newValue } }
    }
    open var possibleTitles: Set<String>?
    open var isSymbolAnimationEnabled = false
    open var buttonGroup: UIBarButtonItemGroup? { group }
    open var badge: UIBarButtonItem.Badge?
    open var hidesSharedBackground = false
    open var sharesBackground = true
    open var axisBehavior: UIBarButtonItem.AxisBehavior {
        get { nashiUnimplemented("UIBarButtonItem.axisBehavior") }
        set { nashiUnimplemented("UIBarButtonItem.axisBehavior") }
    }
    open var identifier: String?
    open var isPaddingRemoved: Bool {
        get { nashiUnimplemented("UIBarButtonItem.isPaddingRemoved") }
        set { nashiUnimplemented("UIBarButtonItem.isPaddingRemoved") }
    }
    open func backButtonBackgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        backButtonBackgroundAdjustments[barMetrics]
    }
    open func setBackButtonBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        backButtonBackgroundAdjustments[barMetrics] = adjustment
    }
    open func backgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        backgroundAdjustments[barMetrics]
    }
    open func setBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        backgroundAdjustments[barMetrics] = adjustment
    }

    // A space equals a space of the same system item and width; another item equals itself only.
    open override func isEqual(_ object: Any?) -> Bool {
        guard systemItem == .flexibleSpace || systemItem == .fixedSpace, let other = object as? UIBarButtonItem else {
            return super.isEqual(object)
        }
        return other === self || other.systemItem == systemItem && other.width == width
    }
    open override var hash: Int {
        guard systemItem == .flexibleSpace || systemItem == .fixedSpace else { return super.hash }
        var hasher = Hasher()
        hasher.combine(systemItem)
        hasher.combine(width)
        return hasher.finalize()
    }

    // A prompt metric without a value of its own reads that of the metric without a prompt.
    private struct MetricsAdjustments {
        private var regular: CGFloat?, compact: CGFloat?, regularPrompt: CGFloat?, compactPrompt: CGFloat?
        subscript(barMetrics: UIBarMetrics) -> CGFloat {
            get {
                switch barMetrics {
                case .default: regular ?? 0
                case .compact: compact ?? 0
                case .defaultPrompt: regularPrompt ?? regular ?? 0
                case .compactPrompt: compactPrompt ?? compact ?? 0
                }
            }
            set {
                switch barMetrics {
                case .default: regular = newValue
                case .compact: compact = newValue
                case .defaultPrompt: regularPrompt = newValue
                case .compactPrompt: compactPrompt = newValue
                }
            }
        }
    }

    // Imported enumerations: every raw value gives a value.
    @frozen public struct SystemItem: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let done = Self(rawValue: 0)!
        public static let cancel = Self(rawValue: 1)!
        public static let edit = Self(rawValue: 2)!
        public static let save = Self(rawValue: 3)!
        public static let add = Self(rawValue: 4)!
        public static let flexibleSpace = Self(rawValue: 5)!
        public static let fixedSpace = Self(rawValue: 6)!
        public static let compose = Self(rawValue: 7)!
        public static let reply = Self(rawValue: 8)!
        public static let action = Self(rawValue: 9)!
        public static let organize = Self(rawValue: 10)!
        public static let bookmarks = Self(rawValue: 11)!
        public static let search = Self(rawValue: 12)!
        public static let refresh = Self(rawValue: 13)!
        public static let stop = Self(rawValue: 14)!
        public static let camera = Self(rawValue: 15)!
        public static let trash = Self(rawValue: 16)!
        public static let play = Self(rawValue: 17)!
        public static let pause = Self(rawValue: 18)!
        public static let rewind = Self(rawValue: 19)!
        public static let fastForward = Self(rawValue: 20)!
        public static let undo = Self(rawValue: 21)!
        public static let redo = Self(rawValue: 22)!
        public static let pageCurl = Self(rawValue: 23)!
        public static let close = Self(rawValue: 24)!
        public static let writingTools = Self(rawValue: 25)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @frozen public struct Style: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let plain = Self(rawValue: 0)!
        public static let bordered = Self(rawValue: 1)!
        public static let prominent = Self(rawValue: 2)!
        public static var done: UIBarButtonItem.Style { .prominent }
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @frozen public enum AxisBehavior: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case automatic, horizontalOnly, verticalPreferred
        public init?(rawValue: Int) { nashiUnimplemented("UIBarButtonItem.AxisBehavior.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIBarButtonItem.AxisBehavior.rawValue") }
    }

    @MainActor public struct Badge: Equatable, Sendable {
        private enum Content: Equatable, Sendable {
            case count(Int), indicator, string(String)
        }
        private let content: Content
        public var backgroundColor: UIColor?
        public var font: UIFont?
        public var foregroundColor: UIColor?
        public var stringValue: String? {
            switch content {
            case .count(let count): count.formatted()
            case .indicator: nil
            case .string(let string): string
            }
        }
        private init(_ content: Content) { self.content = content }
        public static func count(_ count: Int) -> UIBarButtonItem.Badge { Badge(.count(count)) }
        public static func indicator() -> UIBarButtonItem.Badge { Badge(.indicator) }
        public static func string(_ string: String) -> UIBarButtonItem.Badge { Badge(.string(string)) }
        public nonisolated static func == (lhs: UIBarButtonItem.Badge, rhs: UIBarButtonItem.Badge) -> Bool {
            lhs.content == rhs.content && lhs.backgroundColor == rhs.backgroundColor && lhs.font == rhs.font
                && lhs.foregroundColor == rhs.foregroundColor
        }
    }
}
