// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_DrawRect_compile_UIView_contentMode(_ r: Recorder) {
    let _: (UIView) -> UIView.ContentMode = { $0.contentMode }
    let _: (UIView, UIView.ContentMode) -> Void = { $0.contentMode = $1 }
    r.record("compiled", true)
}
