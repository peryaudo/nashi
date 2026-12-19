// SPDX-License-Identifier: Apache-2.0

// The screen of the pinned device (docs/spec/UIKit/AppLaunch.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIScreen)
open class UIScreen: NSObject {
    open class var main: UIScreen { nashiUnimplemented("UIScreen.main") }
    open var bounds: CGRect { nashiUnimplemented("UIScreen.bounds") }
    open var scale: CGFloat { nashiUnimplemented("UIScreen.scale") }
    open var nativeBounds: CGRect { nashiUnimplemented("UIScreen.nativeBounds") }
    open var nativeScale: CGFloat { nashiUnimplemented("UIScreen.nativeScale") }
}
