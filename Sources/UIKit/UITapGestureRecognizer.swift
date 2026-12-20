// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/TouchEvents.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(UITapGestureRecognizer)
open class UITapGestureRecognizer: UIGestureRecognizer {
    open var numberOfTapsRequired = 1
    open var numberOfTouchesRequired = 1
    open var buttonMaskRequired: UIEvent.ButtonMask = .primary
}
