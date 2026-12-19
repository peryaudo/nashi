// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_imageOrientation(_ r: Recorder) {
    let _: (UIImage) -> UIImage.Orientation = { $0.imageOrientation }
    r.record("compiles", true)
}
