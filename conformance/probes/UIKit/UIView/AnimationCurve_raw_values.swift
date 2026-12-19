// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_AnimationCurve_raw_values(_ r: Recorder) {
    r.record("easeInOut", UIView.AnimationCurve.easeInOut.rawValue)
    r.record("easeIn", UIView.AnimationCurve.easeIn.rawValue)
    r.record("easeOut", UIView.AnimationCurve.easeOut.rawValue)
    r.record("linear", UIView.AnimationCurve.linear.rawValue)
    let cases: [UIView.AnimationCurve] = [.easeInOut, .easeIn, .easeOut, .linear]
    let raw = cases.map { $0.rawValue }
    let inputs = Set(raw + raw.map { $0 + 1 } + raw.map { $0 - 1 }).sorted()
    let initialized = inputs.map { UIView.AnimationCurve(rawValue: $0) }
    r.record("inputs", inputs)
    r.record("valid", initialized.map { $0 != nil })
    r.record("returnedRawValues", initialized.compactMap { $0?.rawValue })
}
