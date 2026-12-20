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
    open var isRefreshing: Bool { nashiUnimplemented("UIRefreshControl.isRefreshing") }
    open func beginRefreshing() { nashiUnimplemented("UIRefreshControl.beginRefreshing()") }
    open func endRefreshing() { nashiUnimplemented("UIRefreshControl.endRefreshing()") }
}
