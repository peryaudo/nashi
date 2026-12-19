// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_ContentMode_topRight(_ r: Recorder) {
    let _: UIView.ContentMode = .topRight
    r.record("compiled", true)
}
