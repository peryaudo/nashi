// SPDX-License-Identifier: Apache-2.0

// The screen of the pinned device (docs/spec/UIKit/AppLaunch.md).
import Foundation
import CoreGraphics
internal import NashiRuntime

@MainActor
@objc(UIScreen)
open class UIScreen: NSObject {
    private static let device = UIScreen()
    @MainActor @preconcurrency open class var main: UIScreen { device }
    // screen_metrics and screen_identity, docs/spec/UIKit/AppLaunch.md.
    @MainActor @preconcurrency open var bounds: CGRect { CGRect(origin: .zero, size: InterfaceGeometry.screenSize) }
    open var scale: CGFloat { /* docs/spec/UIKit/AppLaunch.md Q1: pinned device. */ 3 }
    open var nativeBounds: CGRect {
        CGRect(x: 0, y: 0, width: InterfaceGeometry.portraitSize.width * scale, height: InterfaceGeometry.portraitSize.height * scale)
    }
    open var nativeScale: CGFloat { scale }
    // The device's traits, its appearance included (docs/spec/NashiHost/SessionRequests.md, "Appearance").
    open var traitCollection: UITraitCollection { UITraitCollection(values: .device) }
}
