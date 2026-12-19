// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_RenderingMode_alwaysOriginal(_ r: Recorder) {
    let _: UIImage.RenderingMode = UIImage.RenderingMode.alwaysOriginal
    r.record("compiles", true)
}
