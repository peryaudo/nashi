// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_drawHierarchy_in_afterScreenUpdates(_ r: Recorder) {
    let _: (UIView, CGRect, Bool) -> Bool = { $0.drawHierarchy(in: $1, afterScreenUpdates: $2) }
    r.record("compiled", true)
}
