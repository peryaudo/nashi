// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_point_inside_with(_ r: Recorder) {
    let _: (UIView, CGPoint, UIEvent?) -> Bool = { $0.point(inside: $1, with: $2) }
    r.record("compiled", true)
}
