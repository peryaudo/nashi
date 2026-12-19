// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIImage_compile_UIImage_draw_at_blendMode_alpha(_ r: Recorder) {
    let _: (UIImage, CGPoint, CGBlendMode, CGFloat) -> Void = { $0.draw(at: $1, blendMode: $2, alpha: $3) }
    r.record("compiles", true)
}
