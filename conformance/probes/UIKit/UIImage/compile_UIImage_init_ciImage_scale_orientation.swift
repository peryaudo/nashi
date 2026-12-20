// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreImage
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_ciImage_scale_orientation(_ r: Recorder) {
    let _: (CIImage, CGFloat, UIImage.Orientation) -> UIImage = { UIImage(ciImage: $0, scale: $1, orientation: $2) }
    r.record("compiles", true)
}
