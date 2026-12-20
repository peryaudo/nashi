// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UINavigationItem)
open class UINavigationItem: NSObject, @preconcurrency NSCoding {
    public init(title: String) { self.title = title; super.init() }
    internal weak var bar: UINavigationBar?
    internal func changed() { bar?.itemChanged() }
    public required init?(coder: NSCoder) { nashiUnimplemented("UINavigationItem.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UINavigationItem.encode(with:)") }
    open var title: String? = nil { didSet { changed() } }
    open var attributedTitle: AttributedString? {
        get { nashiUnimplemented("UINavigationItem.attributedTitle") }
        set { nashiUnimplemented("UINavigationItem.attributedTitle") }
    }
    open var largeTitle: String? {
        get { nashiUnimplemented("UINavigationItem.largeTitle") }
        set { nashiUnimplemented("UINavigationItem.largeTitle") }
    }
    open var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode = .automatic { didSet { changed() } }
    open var subtitle: String? {
        get { nashiUnimplemented("UINavigationItem.subtitle") }
        set { nashiUnimplemented("UINavigationItem.subtitle") }
    }
    open var attributedSubtitle: AttributedString? {
        get { nashiUnimplemented("UINavigationItem.attributedSubtitle") }
        set { nashiUnimplemented("UINavigationItem.attributedSubtitle") }
    }
    open var largeSubtitle: String? {
        get { nashiUnimplemented("UINavigationItem.largeSubtitle") }
        set { nashiUnimplemented("UINavigationItem.largeSubtitle") }
    }
    open var largeAttributedSubtitle: AttributedString? {
        get { nashiUnimplemented("UINavigationItem.largeAttributedSubtitle") }
        set { nashiUnimplemented("UINavigationItem.largeAttributedSubtitle") }
    }
    open var backButtonTitle: String? = nil { didSet { changed() } }
    open var backButtonDisplayMode: UINavigationItem.BackButtonDisplayMode = .default { didSet { changed() } }
    open var hidesBackButton: Bool = false { didSet { changed() } }
    open func setHidesBackButton(_ hidesBackButton: Bool, animated: Bool) { self.hidesBackButton = hidesBackButton }
    open var backBarButtonItem: UIBarButtonItem? {
        get { nashiUnimplemented("UINavigationItem.backBarButtonItem") }
        set { nashiUnimplemented("UINavigationItem.backBarButtonItem") }
    }
    open var leftBarButtonItem: UIBarButtonItem? {
        get { nashiUnimplemented("UINavigationItem.leftBarButtonItem") }
        set { nashiUnimplemented("UINavigationItem.leftBarButtonItem") }
    }
    open var rightBarButtonItem: UIBarButtonItem? {
        get { nashiUnimplemented("UINavigationItem.rightBarButtonItem") }
        set { nashiUnimplemented("UINavigationItem.rightBarButtonItem") }
    }
    open var leftBarButtonItems: [UIBarButtonItem]? {
        get { nashiUnimplemented("UINavigationItem.leftBarButtonItems") }
        set { nashiUnimplemented("UINavigationItem.leftBarButtonItems") }
    }
    open var rightBarButtonItems: [UIBarButtonItem]? {
        get { nashiUnimplemented("UINavigationItem.rightBarButtonItems") }
        set { nashiUnimplemented("UINavigationItem.rightBarButtonItems") }
    }
    open func setLeftBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        nashiUnimplemented("UINavigationItem.setLeftBarButtonItems(_:animated:)")
    }
    open func setLeftBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        nashiUnimplemented("UINavigationItem.setLeftBarButton(_:animated:)")
    }
    open func setRightBarButtonItems(_ items: [UIBarButtonItem]?, animated: Bool) {
        nashiUnimplemented("UINavigationItem.setRightBarButtonItems(_:animated:)")
    }
    open func setRightBarButton(_ item: UIBarButtonItem?, animated: Bool) {
        nashiUnimplemented("UINavigationItem.setRightBarButton(_:animated:)")
    }
    open var centerItemGroups: [UIBarButtonItemGroup] {
        get { nashiUnimplemented("UINavigationItem.centerItemGroups") }
        set { nashiUnimplemented("UINavigationItem.centerItemGroups") }
    }
    open var leadingItemGroups: [UIBarButtonItemGroup] {
        get { nashiUnimplemented("UINavigationItem.leadingItemGroups") }
        set { nashiUnimplemented("UINavigationItem.leadingItemGroups") }
    }
    open var trailingItemGroups: [UIBarButtonItemGroup] {
        get { nashiUnimplemented("UINavigationItem.trailingItemGroups") }
        set { nashiUnimplemented("UINavigationItem.trailingItemGroups") }
    }
    open var pinnedTrailingGroup: UIBarButtonItemGroup? {
        get { nashiUnimplemented("UINavigationItem.pinnedTrailingGroup") }
        set { nashiUnimplemented("UINavigationItem.pinnedTrailingGroup") }
    }
    open var searchBarPlacementBarButtonItem: UIBarButtonItem { nashiUnimplemented("UINavigationItem.searchBarPlacementBarButtonItem") }
    open var standardAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationItem.standardAppearance") }
        set { nashiUnimplemented("UINavigationItem.standardAppearance") }
    }
    open var compactAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationItem.compactAppearance") }
        set { nashiUnimplemented("UINavigationItem.compactAppearance") }
    }
    open var scrollEdgeAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationItem.scrollEdgeAppearance") }
        set { nashiUnimplemented("UINavigationItem.scrollEdgeAppearance") }
    }
    open var compactScrollEdgeAppearance: UINavigationBarAppearance? {
        get { nashiUnimplemented("UINavigationItem.compactScrollEdgeAppearance") }
        set { nashiUnimplemented("UINavigationItem.compactScrollEdgeAppearance") }
    }
    open var leftItemsSupplementBackButton: Bool {
        get { nashiUnimplemented("UINavigationItem.leftItemsSupplementBackButton") }
        set { nashiUnimplemented("UINavigationItem.leftItemsSupplementBackButton") }
    }
    open var style: UINavigationItem.ItemStyle {
        get { nashiUnimplemented("UINavigationItem.style") }
        set { nashiUnimplemented("UINavigationItem.style") }
    }
    open var titleView: UIView? {
        get { nashiUnimplemented("UINavigationItem.titleView") }
        set { nashiUnimplemented("UINavigationItem.titleView") }
    }
    open var subtitleView: UIView? {
        get { nashiUnimplemented("UINavigationItem.subtitleView") }
        set { nashiUnimplemented("UINavigationItem.subtitleView") }
    }
    open var largeSubtitleView: UIView? {
        get { nashiUnimplemented("UINavigationItem.largeSubtitleView") }
        set { nashiUnimplemented("UINavigationItem.largeSubtitleView") }
    }
    open var prompt: String? {
        get { nashiUnimplemented("UINavigationItem.prompt") }
        set { nashiUnimplemented("UINavigationItem.prompt") }
    }
    open var customizationIdentifier: String? {
        get { nashiUnimplemented("UINavigationItem.customizationIdentifier") }
        set { nashiUnimplemented("UINavigationItem.customizationIdentifier") }
    }
    open var hidesSearchBarWhenScrolling: Bool {
        get { nashiUnimplemented("UINavigationItem.hidesSearchBarWhenScrolling") }
        set { nashiUnimplemented("UINavigationItem.hidesSearchBarWhenScrolling") }
    }
    open var searchBarPlacement: UINavigationItem.SearchBarPlacement { nashiUnimplemented("UINavigationItem.searchBarPlacement") }
    open var preferredSearchBarPlacement: UINavigationItem.SearchBarPlacement {
        get { nashiUnimplemented("UINavigationItem.preferredSearchBarPlacement") }
        set { nashiUnimplemented("UINavigationItem.preferredSearchBarPlacement") }
    }
    open var searchBarPlacementAllowsExternalIntegration: Bool {
        get { nashiUnimplemented("UINavigationItem.searchBarPlacementAllowsExternalIntegration") }
        set { nashiUnimplemented("UINavigationItem.searchBarPlacementAllowsExternalIntegration") }
    }
    open var searchBarPlacementAllowsToolbarIntegration: Bool {
        get { nashiUnimplemented("UINavigationItem.searchBarPlacementAllowsToolbarIntegration") }
        set { nashiUnimplemented("UINavigationItem.searchBarPlacementAllowsToolbarIntegration") }
    }

    @frozen public struct LargeTitleDisplayMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let automatic = Self(rawValue: 0)!
        public static let always = Self(rawValue: 1)!
        public static let never = Self(rawValue: 2)!
        public static let inline = Self(rawValue: 3)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @frozen public struct BackButtonDisplayMode: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let `default` = Self(rawValue: 0)!
        public static let generic = Self(rawValue: 1)!
        public static let minimal = Self(rawValue: 2)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @frozen public struct ItemStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let navigator = Self(rawValue: 0)!
        public static let browser = Self(rawValue: 1)!
        public static let editor = Self(rawValue: 2)!
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }

    @frozen public struct SearchBarPlacement: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public static let automatic = Self(rawValue: 0)!
        public static let integrated = Self(rawValue: 1)!
        public static let stacked = Self(rawValue: 2)!
        public static let integratedCentered = Self(rawValue: 3)!
        public static let integratedButton = Self(rawValue: 4)!
        public static var inline: UINavigationItem.SearchBarPlacement { .integrated }
        public init?(rawValue: Int) { self.rawValue = rawValue }
        public let rawValue: Int
    }
}
