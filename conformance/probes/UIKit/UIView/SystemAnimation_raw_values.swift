// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_SystemAnimation_raw_values(_ r: Recorder) {
    r.record("delete", UIView.SystemAnimation.delete.rawValue)
    let cases: [UIView.SystemAnimation] = [.delete]
    let raw = cases.map { $0.rawValue }
    let inputs = Set(raw + raw.map { $0 + 1 } + raw.filter { $0 > 0 }.map { $0 - 1 }).sorted()
    let initialized = inputs.map { UIView.SystemAnimation(rawValue: $0) }
    r.record("inputs", inputs)
    r.record("valid", initialized.map { $0 != nil })
    r.record("returnedRawValues", initialized.compactMap { $0?.rawValue })
}
