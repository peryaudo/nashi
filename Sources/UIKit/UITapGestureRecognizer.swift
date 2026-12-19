// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(UITapGestureRecognizer)
open class UITapGestureRecognizer: UIGestureRecognizer {
    open var numberOfTapsRequired: Int {
        get { nashiUnimplemented("UITapGestureRecognizer.numberOfTapsRequired") }
        set { nashiUnimplemented("UITapGestureRecognizer.numberOfTapsRequired") }
    }
    open var numberOfTouchesRequired: Int {
        get { nashiUnimplemented("UITapGestureRecognizer.numberOfTouchesRequired") }
        set { nashiUnimplemented("UITapGestureRecognizer.numberOfTouchesRequired") }
    }
    open var buttonMaskRequired: UIEvent.ButtonMask {
        get { nashiUnimplemented("UITapGestureRecognizer.buttonMaskRequired") }
        set { nashiUnimplemented("UITapGestureRecognizer.buttonMaskRequired") }
    }
}
