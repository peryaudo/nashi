// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_traitOverrides(_ r: Recorder) {
    let _: (UIViewController) -> UITraitOverrides = { $0.traitOverrides }
    let _: (UIViewController, UITraitOverrides) -> Void = { $0.traitOverrides = $1 }
    r.record("compiled", true)
}
