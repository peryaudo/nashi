// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_ContentMode_raw_values(_ r: Recorder) {
    r.record("scaleToFill", UIView.ContentMode.scaleToFill.rawValue)
    r.record("scaleAspectFit", UIView.ContentMode.scaleAspectFit.rawValue)
    r.record("scaleAspectFill", UIView.ContentMode.scaleAspectFill.rawValue)
    r.record("redraw", UIView.ContentMode.redraw.rawValue)
    r.record("center", UIView.ContentMode.center.rawValue)
    r.record("top", UIView.ContentMode.top.rawValue)
    r.record("bottom", UIView.ContentMode.bottom.rawValue)
    r.record("left", UIView.ContentMode.left.rawValue)
    r.record("right", UIView.ContentMode.right.rawValue)
    r.record("topLeft", UIView.ContentMode.topLeft.rawValue)
    r.record("topRight", UIView.ContentMode.topRight.rawValue)
    r.record("bottomLeft", UIView.ContentMode.bottomLeft.rawValue)
    r.record("bottomRight", UIView.ContentMode.bottomRight.rawValue)
    let cases: [UIView.ContentMode] = [.scaleToFill, .scaleAspectFit, .scaleAspectFill, .redraw, .center, .top, .bottom, .left, .right, .topLeft, .topRight, .bottomLeft, .bottomRight]
    let raw = cases.map { $0.rawValue }
    let inputs = Set(raw + raw.map { $0 + 1 } + raw.map { $0 - 1 }).sorted()
    let initialized = inputs.map { UIView.ContentMode(rawValue: $0) }
    r.record("inputs", inputs)
    r.record("valid", initialized.map { $0 != nil })
    r.record("returnedRawValues", initialized.compactMap { $0?.rawValue })
}
