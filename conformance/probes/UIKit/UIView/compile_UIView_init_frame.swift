// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_init_frame(_ r: Recorder) {
    let _: (CGRect) -> UIView = { UIView(frame: $0) }
    r.record("compiled", true)
}
