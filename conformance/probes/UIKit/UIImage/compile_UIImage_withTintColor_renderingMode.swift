// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_withTintColor_renderingMode(_ r: Recorder) {
    let _: (UIImage, UIColor, UIImage.RenderingMode) -> UIImage = { $0.withTintColor($1, renderingMode: $2) }
    r.record("compiles", true)
}
