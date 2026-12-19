// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_AnimationTransition_raw_values(_ r: Recorder) {
    r.record("none", UIView.AnimationTransition.none.rawValue)
    r.record("flipFromLeft", UIView.AnimationTransition.flipFromLeft.rawValue)
    r.record("flipFromRight", UIView.AnimationTransition.flipFromRight.rawValue)
    r.record("curlUp", UIView.AnimationTransition.curlUp.rawValue)
    r.record("curlDown", UIView.AnimationTransition.curlDown.rawValue)
    let cases: [UIView.AnimationTransition] = [.none, .flipFromLeft, .flipFromRight, .curlUp, .curlDown]
    let raw = cases.map { $0.rawValue }
    let inputs = Set(raw + raw.map { $0 + 1 } + raw.map { $0 - 1 }).sorted()
    let initialized = inputs.map { UIView.AnimationTransition(rawValue: $0) }
    r.record("inputs", inputs)
    r.record("valid", initialized.map { $0 != nil })
    r.record("returnedRawValues", initialized.compactMap { $0?.rawValue })
}
