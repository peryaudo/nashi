// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_draw_at(_ r: Recorder) {
    let _: (UIImage, CGPoint) -> Void = { $0.draw(at: $1) }
    r.record("compiles", true)
}
