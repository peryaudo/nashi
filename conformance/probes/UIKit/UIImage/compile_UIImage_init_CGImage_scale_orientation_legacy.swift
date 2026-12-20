// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_CGImage_scale_orientation_legacy(_ r: Recorder) {
    let _: (CGImage, CGFloat, UIImage.Orientation) -> UIImage = { UIImage(CGImage: $0, scale: $1, orientation: $2) }
    r.record("compiles", true)
}
