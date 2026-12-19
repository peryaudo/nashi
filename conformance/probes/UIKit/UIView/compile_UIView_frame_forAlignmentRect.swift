// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_frame_forAlignmentRect(_ r: Recorder) {
    let _: (UIView, CGRect) -> CGRect = { $0.frame(forAlignmentRect: $1) }
    r.record("compiled", true)
}
