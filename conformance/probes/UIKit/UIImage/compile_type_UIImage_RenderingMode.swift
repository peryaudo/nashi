// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_type_UIImage_RenderingMode(_ r: Recorder) {
    let _ = UIImage.RenderingMode.self
    r.record("compiles", true)
}
