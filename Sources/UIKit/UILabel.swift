// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

/// Text and font storage, and the inherited view hierarchy and responder behavior.
@MainActor
@objc(UILabel)
open class UILabel: UIView {
    public override init(frame: CGRect) { super.init(frame: frame) }
    public required init?(coder: NSCoder) { nashiUnimplemented("UILabel.init(coder:)") }
    internal init(navigationFrame: CGRect) { super.init(frame: navigationFrame) }
    internal var isNavigationTitle = false
    open var text: String?
    private var storedFont = UIFont.systemFont(ofSize: 17)
    open var font: UIFont! {
        get { storedFont }
        set { storedFont = newValue ?? UIFont.systemFont(ofSize: 17) }
    }
}

// Nashi-owned Swift ABI entry point for the hosted navigation bar in SwiftUI.
@_silgen_name("_NashiMakeNavigationLabel")
@usableFromInline
@MainActor
internal func nashiMakeNavigationLabel(_ frame: CGRect) -> UILabel {
    let label = UILabel(navigationFrame: frame)
    label.isNavigationTitle = true
    return label
}

// Search placeholders use a dedicated internal label in the hosted field.
@MainActor private final class SearchPlaceholderLabel: UILabel {}

@_silgen_name("_NashiMakeSearchLabel")
@usableFromInline
@MainActor
internal func nashiMakeSearchLabel(_ frame: CGRect) -> UILabel {
    SearchPlaceholderLabel(navigationFrame: frame)
}

@_silgen_name("_NashiMakeRefreshStatusLabel")
@usableFromInline
@MainActor
internal func nashiMakeRefreshStatusLabel(_ frame: CGRect) -> UILabel {
    let label = UILabel(navigationFrame: frame)
    label.initialContentAlpha = 0
    return label
}
