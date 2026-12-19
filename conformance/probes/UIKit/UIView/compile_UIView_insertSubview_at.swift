// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_insertSubview_at(_ r: Recorder) {
    let _: (UIView, UIView, Int) -> Void = { $0.insertSubview($1, at: $2) }
    r.record("compiled", true)
}
