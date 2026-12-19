// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withRenderingMode(_ r: Recorder) {
    let _: (UIImage, UIImage.RenderingMode) -> UIImage = { $0.withRenderingMode($1) }
    r.record("compiles", true)
}
