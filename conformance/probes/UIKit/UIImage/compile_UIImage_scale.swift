// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_scale(_ r: Recorder) {
    let _: (UIImage) -> CGFloat = { $0.scale }
    r.record("compiles", true)
}
