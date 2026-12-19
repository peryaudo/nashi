// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_Orientation_rightMirrored(_ r: Recorder) {
    let _: UIImage.Orientation = UIImage.Orientation.rightMirrored
    r.record("compiles", true)
}
