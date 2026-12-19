// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_RenderingMode_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIImage.RenderingMode? = { UIImage.RenderingMode(rawValue: $0) }
    r.record("compiles", true)
}
