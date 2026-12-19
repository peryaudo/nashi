// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_cornerConfiguration(_ r: Recorder) {
    let _: (UIView) -> UICornerConfiguration = { $0.cornerConfiguration }
    let _: (UIView, UICornerConfiguration) -> Void = { $0.cornerConfiguration = $1 }
    r.record("compiled", true)
}
