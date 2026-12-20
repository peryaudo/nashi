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
