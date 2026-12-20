// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UINavigationItem)
open class UINavigationItem: NSObject, @preconcurrency NSCoding {
    public init(title: String) { nashiUnimplemented("UINavigationItem.init(title:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UINavigationItem.init(coder:)") }
    public nonisolated func encode(with coder: NSCoder) { nashiUnimplemented("UINavigationItem.encode(with:)") }
    open var title: String? {
        get { nashiUnimplemented("UINavigationItem.title") }
        set { nashiUnimplemented("UINavigationItem.title") }
    }
    open var attributedTitle: AttributedString? {
        get { nashiUnimplemented("UINavigationItem.attributedTitle") }
        set { nashiUnimplemented("UINavigationItem.attributedTitle") }
    }
    open var largeTitle: String? {
        get { nashiUnimplemented("UINavigationItem.largeTitle") }
        set { nashiUnimplemented("UINavigationItem.largeTitle") }
    }
    open var largeTitleDisplayMode: UINavigationItem.LargeTitleDisplayMode {
        get { nashiUnimplemented("UINavigationItem.largeTitleDisplayMode") }
        set { nashiUnimplemented("UINavigationItem.largeTitleDisplayMode") }
    }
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
    open var backButtonTitle: String? {
        get { nashiUnimplemented("UINavigationItem.backButtonTitle") }
        set { nashiUnimplemented("UINavigationItem.backButtonTitle") }
    }
    open var backButtonDisplayMode: UINavigationItem.BackButtonDisplayMode {
        get { nashiUnimplemented("UINavigationItem.backButtonDisplayMode") }
        set { nashiUnimplemented("UINavigationItem.backButtonDisplayMode") }
    }
    open var hidesBackButton: Bool {
        get { nashiUnimplemented("UINavigationItem.hidesBackButton") }
        set { nashiUnimplemented("UINavigationItem.hidesBackButton") }
    }
    open func setHidesBackButton(_ hidesBackButton: Bool, animated: Bool) { nashiUnimplemented("UINavigationItem.setHidesBackButton(_:animated:)") }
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

    public enum LargeTitleDisplayMode: RawRepresentable, Hashable, Sendable {
        case automatic
        case always
        case never
        case inline
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationItem.LargeTitleDisplayMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationItem.LargeTitleDisplayMode.rawValue") }
    }

    public enum BackButtonDisplayMode: RawRepresentable, Hashable, Sendable {
        case `default`
        case generic
        case minimal
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationItem.BackButtonDisplayMode.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationItem.BackButtonDisplayMode.rawValue") }
    }

    public enum ItemStyle: RawRepresentable, Hashable, Sendable {
        case navigator
        case browser
        case editor
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationItem.ItemStyle.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationItem.ItemStyle.rawValue") }
    }

    public enum SearchBarPlacement: RawRepresentable, Hashable, Sendable {
        case automatic
        case stacked
        case integrated
        case integratedButton
        case integratedCentered
        public static var inline: UINavigationItem.SearchBarPlacement { nashiUnimplemented("UINavigationItem.SearchBarPlacement.inline") }
        public init?(rawValue: Int) { nashiUnimplemented("UINavigationItem.SearchBarPlacement.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UINavigationItem.SearchBarPlacement.rawValue") }
    }
}
