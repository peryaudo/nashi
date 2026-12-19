// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_ContentMode_redraw(_ r: Recorder) {
    let _: UIView.ContentMode = .redraw
    r.record("compiled", true)
}
