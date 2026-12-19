// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_ContentMode_scaleAspectFit(_ r: Recorder) {
    let _: UIView.ContentMode = .scaleAspectFit
    r.record("compiled", true)
}
