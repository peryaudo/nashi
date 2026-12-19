// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_TintAdjustmentMode_raw_values(_ r: Recorder) {
    r.record("automatic", UIView.TintAdjustmentMode.automatic.rawValue)
    r.record("normal", UIView.TintAdjustmentMode.normal.rawValue)
    r.record("dimmed", UIView.TintAdjustmentMode.dimmed.rawValue)
    let cases: [UIView.TintAdjustmentMode] = [.automatic, .normal, .dimmed]
    let raw = cases.map { $0.rawValue }
    let inputs = Set(raw + raw.map { $0 + 1 } + raw.map { $0 - 1 }).sorted()
    let initialized = inputs.map { UIView.TintAdjustmentMode(rawValue: $0) }
    r.record("inputs", inputs)
    r.record("valid", initialized.map { $0 != nil })
    r.record("returnedRawValues", initialized.compactMap { $0?.rawValue })
}
