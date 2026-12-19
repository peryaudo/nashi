// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_cgImage_scale_orientation(_ r: Recorder) {
    let _: (CGImage, CGFloat, UIImage.Orientation) -> UIImage = { UIImage(cgImage: $0, scale: $1, orientation: $2) }
    r.record("compiles", true)
}
