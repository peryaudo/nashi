// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreImage
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_CIImage_scale_orientation_legacy(_ r: Recorder) {
    let _: (CIImage, CGFloat, UIImage.Orientation) -> UIImage = { UIImage(CIImage: $0, scale: $1, orientation: $2) }
    r.record("compiles", true)
}
