// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_stretchableImage_withLeftCapWidth_topCapHeight(_ r: Recorder) {
    let _: (UIImage, Int, Int) -> UIImage = { $0.stretchableImage(withLeftCapWidth: $1, topCapHeight: $2) }
    r.record("compiles", true)
}
