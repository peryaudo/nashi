// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UIBarButtonItem.md. What is left out is in
// docs/known-gaps/UIKit/UIBarButtonItem.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIBarItem)
open class UIBarItem: NSObject, @preconcurrency NSCoding {
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIBarItem.init()") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIBarItem.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UIBarItem.encode(with:)") }
    open var title: String? {
        get { nashiUnimplemented("UIBarItem.title") }
        set { nashiUnimplemented("UIBarItem.title") }
    }
    open var image: UIImage? {
        get { nashiUnimplemented("UIBarItem.image") }
        set { nashiUnimplemented("UIBarItem.image") }
    }
    open var landscapeImagePhone: UIImage? {
        get { nashiUnimplemented("UIBarItem.landscapeImagePhone") }
        set { nashiUnimplemented("UIBarItem.landscapeImagePhone") }
    }
    open var largeContentSizeImage: UIImage? {
        get { nashiUnimplemented("UIBarItem.largeContentSizeImage") }
        set { nashiUnimplemented("UIBarItem.largeContentSizeImage") }
    }
    open var imageInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIBarItem.imageInsets") }
        set { nashiUnimplemented("UIBarItem.imageInsets") }
    }
    open var landscapeImagePhoneInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIBarItem.landscapeImagePhoneInsets") }
        set { nashiUnimplemented("UIBarItem.landscapeImagePhoneInsets") }
    }
    open var largeContentSizeImageInsets: UIEdgeInsets {
        get { nashiUnimplemented("UIBarItem.largeContentSizeImageInsets") }
        set { nashiUnimplemented("UIBarItem.largeContentSizeImageInsets") }
    }
    open var isEnabled: Bool {
        get { nashiUnimplemented("UIBarItem.isEnabled") }
        set { nashiUnimplemented("UIBarItem.isEnabled") }
    }
    open var tag: Int {
        get { nashiUnimplemented("UIBarItem.tag") }
        set { nashiUnimplemented("UIBarItem.tag") }
    }
}

@MainActor
@objc(UIBarButtonItem)
open class UIBarButtonItem: UIBarItem {
    @MainActor @preconcurrency public override init() { nashiUnimplemented("UIBarButtonItem.init()") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UIBarButtonItem.init(coder:)") }
    public convenience init(title: String?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        nashiUnimplemented("UIBarButtonItem.init(title:style:target:action:)")
    }
    public convenience init(image: UIImage?, style: UIBarButtonItem.Style, target: Any?, action: Selector?) {
        nashiUnimplemented("UIBarButtonItem.init(image:style:target:action:)")
    }
    public convenience init(image: UIImage?, landscapeImagePhone: UIImage?, style: UIBarButtonItem.Style, target: Any?,
                            action: Selector?) {
        nashiUnimplemented("UIBarButtonItem.init(image:landscapeImagePhone:style:target:action:)")
    }
    public convenience init(barButtonSystemItem systemItem: UIBarButtonItem.SystemItem, target: Any?, action: Selector?) {
        nashiUnimplemented("UIBarButtonItem.init(barButtonSystemItem:target:action:)")
    }
    public convenience init(customView: UIView) {
        nashiUnimplemented("UIBarButtonItem.init(customView:)")
    }
    open class func fixedSpace(_ width: CGFloat) -> Self {
        nashiUnimplemented("UIBarButtonItem.fixedSpace(_:)")
    }
    open class func fixedSpace() -> Self {
        nashiUnimplemented("UIBarButtonItem.fixedSpace()")
    }
    open class func flexibleSpace() -> Self {
        nashiUnimplemented("UIBarButtonItem.flexibleSpace()")
    }
    open func creatingOptionalGroup(customizationIdentifier: String,
                                    isInDefaultCustomization: Bool = true) -> UIBarButtonItemGroup {
        nashiUnimplemented("UIBarButtonItem.creatingOptionalGroup(customizationIdentifier:isInDefaultCustomization:)")
    }
    open func creatingFixedGroup() -> UIBarButtonItemGroup {
        nashiUnimplemented("UIBarButtonItem.creatingFixedGroup()")
    }
    open func creatingMovableGroup(customizationIdentifier: String) -> UIBarButtonItemGroup {
        nashiUnimplemented("UIBarButtonItem.creatingMovableGroup(customizationIdentifier:)")
    }
    open var customView: UIView? {
        get { nashiUnimplemented("UIBarButtonItem.customView") }
        set { nashiUnimplemented("UIBarButtonItem.customView") }
    }
    open var changesSelectionAsPrimaryAction: Bool {
        get { nashiUnimplemented("UIBarButtonItem.changesSelectionAsPrimaryAction") }
        set { nashiUnimplemented("UIBarButtonItem.changesSelectionAsPrimaryAction") }
    }
    open var action: Selector? {
        get { nashiUnimplemented("UIBarButtonItem.action") }
        set { nashiUnimplemented("UIBarButtonItem.action") }
    }
    open var target: AnyObject? {
        get { nashiUnimplemented("UIBarButtonItem.target") }
        set { nashiUnimplemented("UIBarButtonItem.target") }
    }
    open var style: UIBarButtonItem.Style {
        get { nashiUnimplemented("UIBarButtonItem.style") }
        set { nashiUnimplemented("UIBarButtonItem.style") }
    }
    open var tintColor: UIColor? {
        get { nashiUnimplemented("UIBarButtonItem.tintColor") }
        set { nashiUnimplemented("UIBarButtonItem.tintColor") }
    }
    open var isHidden: Bool {
        get { nashiUnimplemented("UIBarButtonItem.isHidden") }
        set { nashiUnimplemented("UIBarButtonItem.isHidden") }
    }
    open var isSelected: Bool {
        get { nashiUnimplemented("UIBarButtonItem.isSelected") }
        set { nashiUnimplemented("UIBarButtonItem.isSelected") }
    }
    open var width: CGFloat {
        get { nashiUnimplemented("UIBarButtonItem.width") }
        set { nashiUnimplemented("UIBarButtonItem.width") }
    }
    open var possibleTitles: Set<String>? {
        get { nashiUnimplemented("UIBarButtonItem.possibleTitles") }
        set { nashiUnimplemented("UIBarButtonItem.possibleTitles") }
    }
    open var isSymbolAnimationEnabled: Bool {
        get { nashiUnimplemented("UIBarButtonItem.isSymbolAnimationEnabled") }
        set { nashiUnimplemented("UIBarButtonItem.isSymbolAnimationEnabled") }
    }
    open var buttonGroup: UIBarButtonItemGroup? { nashiUnimplemented("UIBarButtonItem.buttonGroup") }
    open var badge: UIBarButtonItem.Badge? {
        get { nashiUnimplemented("UIBarButtonItem.badge") }
        set { nashiUnimplemented("UIBarButtonItem.badge") }
    }
    open var hidesSharedBackground: Bool {
        get { nashiUnimplemented("UIBarButtonItem.hidesSharedBackground") }
        set { nashiUnimplemented("UIBarButtonItem.hidesSharedBackground") }
    }
    open var sharesBackground: Bool {
        get { nashiUnimplemented("UIBarButtonItem.sharesBackground") }
        set { nashiUnimplemented("UIBarButtonItem.sharesBackground") }
    }
    open var axisBehavior: UIBarButtonItem.AxisBehavior {
        get { nashiUnimplemented("UIBarButtonItem.axisBehavior") }
        set { nashiUnimplemented("UIBarButtonItem.axisBehavior") }
    }
    open var identifier: String? {
        get { nashiUnimplemented("UIBarButtonItem.identifier") }
        set { nashiUnimplemented("UIBarButtonItem.identifier") }
    }
    open var isPaddingRemoved: Bool {
        get { nashiUnimplemented("UIBarButtonItem.isPaddingRemoved") }
        set { nashiUnimplemented("UIBarButtonItem.isPaddingRemoved") }
    }
    open func backButtonBackgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        nashiUnimplemented("UIBarButtonItem.backButtonBackgroundVerticalPositionAdjustment(for:)")
    }
    open func setBackButtonBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        nashiUnimplemented("UIBarButtonItem.setBackButtonBackgroundVerticalPositionAdjustment(_:for:)")
    }
    open func backgroundVerticalPositionAdjustment(for barMetrics: UIBarMetrics) -> CGFloat {
        nashiUnimplemented("UIBarButtonItem.backgroundVerticalPositionAdjustment(for:)")
    }
    open func setBackgroundVerticalPositionAdjustment(_ adjustment: CGFloat, for barMetrics: UIBarMetrics) {
        nashiUnimplemented("UIBarButtonItem.setBackgroundVerticalPositionAdjustment(_:for:)")
    }

    @frozen public enum SystemItem: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case done, cancel, edit, save, add, flexibleSpace, fixedSpace, compose, reply, action, organize, bookmarks
        case search, refresh, stop, camera, trash, play, pause, rewind, fastForward, undo, redo, pageCurl, close
        case writingTools
        public init?(rawValue: Int) { nashiUnimplemented("UIBarButtonItem.SystemItem.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIBarButtonItem.SystemItem.rawValue") }
    }

    @frozen public enum Style: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case plain, bordered, prominent
        public static var done: UIBarButtonItem.Style { nashiUnimplemented("UIBarButtonItem.Style.done") }
        public init?(rawValue: Int) { nashiUnimplemented("UIBarButtonItem.Style.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIBarButtonItem.Style.rawValue") }
    }

    @frozen public enum AxisBehavior: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case automatic, horizontalOnly, verticalPreferred
        public init?(rawValue: Int) { nashiUnimplemented("UIBarButtonItem.AxisBehavior.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIBarButtonItem.AxisBehavior.rawValue") }
    }

    @MainActor public struct Badge: Equatable, Sendable {
        public var backgroundColor: UIColor? {
            get { nashiUnimplemented("UIBarButtonItem.Badge.backgroundColor") }
            set { nashiUnimplemented("UIBarButtonItem.Badge.backgroundColor") }
        }
        public var font: UIFont? {
            get { nashiUnimplemented("UIBarButtonItem.Badge.font") }
            set { nashiUnimplemented("UIBarButtonItem.Badge.font") }
        }
        public var foregroundColor: UIColor? {
            get { nashiUnimplemented("UIBarButtonItem.Badge.foregroundColor") }
            set { nashiUnimplemented("UIBarButtonItem.Badge.foregroundColor") }
        }
        public var stringValue: String? { nashiUnimplemented("UIBarButtonItem.Badge.stringValue") }
        public static func count(_ count: Int) -> UIBarButtonItem.Badge {
            nashiUnimplemented("UIBarButtonItem.Badge.count(_:)")
        }
        public static func indicator() -> UIBarButtonItem.Badge {
            nashiUnimplemented("UIBarButtonItem.Badge.indicator()")
        }
        public static func string(_ string: String) -> UIBarButtonItem.Badge {
            nashiUnimplemented("UIBarButtonItem.Badge.string(_:)")
        }
        public nonisolated static func == (lhs: UIBarButtonItem.Badge, rhs: UIBarButtonItem.Badge) -> Bool {
            nashiUnimplemented("UIBarButtonItem.Badge.==(_:_:)")
        }
    }
}
