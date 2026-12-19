// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class DrawOverride: UIView {
    override func draw(_ rect: CGRect) {}
}

@MainActor
func probe_UIKit_DrawRect_compile_UIView_draw(_ r: Recorder) {
    let _: (UIView, CGRect) -> Void = { $0.draw($1) }
    let _: UIView.Type = DrawOverride.self
    r.record("compiled", true)
}
