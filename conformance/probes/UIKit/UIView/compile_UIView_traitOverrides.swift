// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_traitOverrides(_ r: Recorder) {
    let _: (UIView) -> UITraitOverrides = { $0.traitOverrides }
    let _: (UIView, UITraitOverrides) -> Void = { $0.traitOverrides = $1 }
    r.record("compiled", true)
}
