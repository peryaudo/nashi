// SPDX-License-Identifier: Apache-2.0
// Declarations of docs/spec/SwiftUI/SearchableField.md, "UIKit types of the probes". The initializers and
// tintColor are inherited from UIView and UITextField; what is left out is in
// docs/known-gaps/SwiftUI/SearchableField.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UISearchBar)
open class UISearchBar: UIView {
    @frozen public enum Style: UInt, Hashable, Sendable, BitwiseCopyable {
        case `default` = 0, prominent = 1, minimal = 2
    }

    open var placeholder: String? {
        get { nashiUnimplemented("UISearchBar.placeholder") }
        set { nashiUnimplemented("UISearchBar.placeholder") }
    }
    open var prompt: String? {
        get { nashiUnimplemented("UISearchBar.prompt") }
        set { nashiUnimplemented("UISearchBar.prompt") }
    }
    private lazy var storedSearchTextField = UISearchTextField()
    open var text: String? {
        get { nashiUnimplemented("UISearchBar.text") }
        set { searchTextField.text = newValue }
    }
    open var searchTextField: UISearchTextField { storedSearchTextField }
    open var isEnabled: Bool {
        get { nashiUnimplemented("UISearchBar.isEnabled") }
        set { nashiUnimplemented("UISearchBar.isEnabled") }
    }
    open var barTintColor: UIColor? {
        get { nashiUnimplemented("UISearchBar.barTintColor") }
        set { nashiUnimplemented("UISearchBar.barTintColor") }
    }
    open var searchBarStyle: UISearchBar.Style {
        get { nashiUnimplemented("UISearchBar.searchBarStyle") }
        set { nashiUnimplemented("UISearchBar.searchBarStyle") }
    }
    open var isTranslucent: Bool {
        get { nashiUnimplemented("UISearchBar.isTranslucent") }
        set { nashiUnimplemented("UISearchBar.isTranslucent") }
    }
    open var barStyle: UIBarStyle {
        get { nashiUnimplemented("UISearchBar.barStyle") }
        set { nashiUnimplemented("UISearchBar.barStyle") }
    }
    open var showsBookmarkButton: Bool {
        get { nashiUnimplemented("UISearchBar.showsBookmarkButton") }
        set { nashiUnimplemented("UISearchBar.showsBookmarkButton") }
    }
    open var showsCancelButton: Bool {
        get { nashiUnimplemented("UISearchBar.showsCancelButton") }
        set { nashiUnimplemented("UISearchBar.showsCancelButton") }
    }
    open func setShowsCancelButton(_ showsCancelButton: Bool, animated: Bool) {
        nashiUnimplemented("UISearchBar.setShowsCancelButton(_:animated:)")
    }
    open var showsSearchResultsButton: Bool {
        get { nashiUnimplemented("UISearchBar.showsSearchResultsButton") }
        set { nashiUnimplemented("UISearchBar.showsSearchResultsButton") }
    }
    open var isSearchResultsButtonSelected: Bool {
        get { nashiUnimplemented("UISearchBar.isSearchResultsButtonSelected") }
        set { nashiUnimplemented("UISearchBar.isSearchResultsButtonSelected") }
    }
    open var backgroundImage: UIImage? {
        get { nashiUnimplemented("UISearchBar.backgroundImage") }
        set { nashiUnimplemented("UISearchBar.backgroundImage") }
    }
    open func backgroundImage(for barPosition: UIBarPosition, barMetrics: UIBarMetrics) -> UIImage? {
        nashiUnimplemented("UISearchBar.backgroundImage(for:barMetrics:)")
    }
    open func setBackgroundImage(_ backgroundImage: UIImage?, for barPosition: UIBarPosition, barMetrics: UIBarMetrics) {
        nashiUnimplemented("UISearchBar.setBackgroundImage(_:for:barMetrics:)")
    }
    open var scopeButtonTitles: [String]? {
        get { nashiUnimplemented("UISearchBar.scopeButtonTitles") }
        set { nashiUnimplemented("UISearchBar.scopeButtonTitles") }
    }
    open var selectedScopeButtonIndex: Int {
        get { nashiUnimplemented("UISearchBar.selectedScopeButtonIndex") }
        set { nashiUnimplemented("UISearchBar.selectedScopeButtonIndex") }
    }
    open var showsScopeBar: Bool {
        get { nashiUnimplemented("UISearchBar.showsScopeBar") }
        set { nashiUnimplemented("UISearchBar.showsScopeBar") }
    }
    open func setShowsScope(_ show: Bool, animated animate: Bool) {
        nashiUnimplemented("UISearchBar.setShowsScope(_:animated:)")
    }
    open var scopeBarBackgroundImage: UIImage? {
        get { nashiUnimplemented("UISearchBar.scopeBarBackgroundImage") }
        set { nashiUnimplemented("UISearchBar.scopeBarBackgroundImage") }
    }
    open var isLookToDictateEnabled: Bool {
        get { nashiUnimplemented("UISearchBar.isLookToDictateEnabled") }
        set { nashiUnimplemented("UISearchBar.isLookToDictateEnabled") }
    }
}

@MainActor
@objc(UISearchTextField)
open class UISearchTextField: UITextField {
    // docs/spec/UIKit/AccessibilityBasics.md, "Search fields".
    internal override var accessibilityDefaults: AccessibilityDefaults {
        let entered = text ?? ""
        var traits: UIAccessibilityTraits = [.searchField, .nashiTextEntry]
        if isFirstResponder { traits.insert(.nashiEditing) }
        return AccessibilityDefaults(isElement: true, label: "Search",
                                     value: entered.isEmpty ? placeholder : entered, traits: traits)
    }
    open var allowsDeletingTokens: Bool {
        get { nashiUnimplemented("UISearchTextField.allowsDeletingTokens") }
        set { nashiUnimplemented("UISearchTextField.allowsDeletingTokens") }
    }
    open var allowsCopyingTokens: Bool {
        get { nashiUnimplemented("UISearchTextField.allowsCopyingTokens") }
        set { nashiUnimplemented("UISearchTextField.allowsCopyingTokens") }
    }
    open var tokenBackgroundColor: UIColor! {
        get { nashiUnimplemented("UISearchTextField.tokenBackgroundColor") }
        set { nashiUnimplemented("UISearchTextField.tokenBackgroundColor") }
    }
}
