// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_largeContentImage(_ r: Recorder) {
    let _: (UIView) -> UIImage? = { $0.largeContentImage }
    let _: (UIView, UIImage?) -> Void = { $0.largeContentImage = $1 }
    r.record("compiled", true)
}
