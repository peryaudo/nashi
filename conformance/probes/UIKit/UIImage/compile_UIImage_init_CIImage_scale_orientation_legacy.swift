// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import CoreImage
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_init_CIImage_scale_orientation_legacy(_ r: Recorder) {
    let _: (CIImage, CGFloat, UIImage.Orientation) -> UIImage = UIImage.init(ciImage:scale:orientation:)
    r.record("compiles", true)
}
