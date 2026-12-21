// SPDX-License-Identifier: Apache-2.0
// Declarations of docs/spec/SwiftUI/SearchableField.md, "UIKit types of the probes". The initializers and
// tintColor are inherited from UIView; what is left out is in docs/known-gaps/SwiftUI/SearchableField.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(UIRefreshControl)
open class UIRefreshControl: UIControl {
    open var attributedTitle: NSAttributedString? {
        get { nashiUnimplemented("UIRefreshControl.attributedTitle") }
        set { nashiUnimplemented("UIRefreshControl.attributedTitle") }
    }
    open private(set) var isRefreshing = false
    // docs/spec/SwiftUI/SearchableField.md, UIKit types of the probes.
    open func beginRefreshing() { isRefreshing = true }
    open func endRefreshing() { isRefreshing = false }
}
