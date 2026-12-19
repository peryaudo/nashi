// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_ResizingMode_tile(_ r: Recorder) {
    let _: UIImage.ResizingMode = UIImage.ResizingMode.tile
    r.record("compiles", true)
}
