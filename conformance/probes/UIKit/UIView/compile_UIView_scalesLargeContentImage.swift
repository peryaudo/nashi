// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_scalesLargeContentImage(_ r: Recorder) {
    let _: (UIView) -> Bool = { $0.scalesLargeContentImage }
    let _: (UIView, Bool) -> Void = { $0.scalesLargeContentImage = $1 }
    r.record("compiled", true)
}
