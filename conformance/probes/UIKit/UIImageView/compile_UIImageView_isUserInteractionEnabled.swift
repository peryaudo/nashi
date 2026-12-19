// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_isUserInteractionEnabled(_ r: Recorder) {
    let _: (UIImageView) -> Bool = { $0.isUserInteractionEnabled }
    let _: (UIImageView, Bool) -> Void = { $0.isUserInteractionEnabled = $1 }
    r.record("compiled", true)
}
