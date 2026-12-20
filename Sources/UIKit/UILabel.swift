// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/UINavigationController.md. What is left out is in
// docs/known-gaps/UIKit/UINavigationController.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

/// Only what the title of a navigation bar needs.
@MainActor
@objc(UILabel)
open class UILabel: UIView {
    public override init(frame: CGRect) { nashiUnimplemented("UILabel.init(frame:)") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UILabel.init(coder:)") }
    open var text: String? {
        get { nashiUnimplemented("UILabel.text") }
        set { nashiUnimplemented("UILabel.text") }
    }
    open var font: UIFont! {
        get { nashiUnimplemented("UILabel.font") }
        set { nashiUnimplemented("UILabel.font") }
    }
}
