// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_priority_construction_and_order(_ r: Recorder) {
    let inputs: [Float] = [0, -1, 1001, 999.5]
    r.record("kept", inputs.map { Double(UILayoutPriority($0).rawValue) })
    r.record("labelled", inputs.map { Double(UILayoutPriority(rawValue: $0).rawValue) })
    r.record("less", [UILayoutPriority(0) < .fittingSizeLevel, UILayoutPriority(999.5) < .required,
                      UILayoutPriority.required < UILayoutPriority(1001), UILayoutPriority.defaultHigh < UILayoutPriority.defaultLow])
    r.record("equal", [UILayoutPriority(750) == .defaultHigh, UILayoutPriority(250) == .defaultHigh])
    r.record("set", Set<UILayoutPriority>([.defaultLow, UILayoutPriority(250), .required]).count)
}
