// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_Orientation_right(_ r: Recorder) {
    let _: UIImage.Orientation = UIImage.Orientation.right
    r.record("compiles", true)
}
