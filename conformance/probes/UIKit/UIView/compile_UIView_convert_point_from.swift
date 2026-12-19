// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_convert_point_from(_ r: Recorder) {
    let _: (UIView, CGPoint, UIView?) -> CGPoint = { $0.convert($1, from: $2) }
    r.record("compiled", true)
}
