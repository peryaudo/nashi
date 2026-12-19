// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_contentScaleFactor(_ r: Recorder) {
    let _: (UIView) -> CGFloat = { $0.contentScaleFactor }
    let _: (UIView, CGFloat) -> Void = { $0.contentScaleFactor = $1 }
    r.record("compiled", true)
}
