// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_tintColor(_ r: Recorder) {
    let _: (UIImageView) -> UIColor? = { $0.tintColor }
    let _: (UIImageView, UIColor?) -> Void = { $0.tintColor = $1 }
    r.record("compiled", true)
}
