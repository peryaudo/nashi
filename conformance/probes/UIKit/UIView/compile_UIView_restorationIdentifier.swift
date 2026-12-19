// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_restorationIdentifier(_ r: Recorder) {
    let _: (UIView) -> String? = { $0.restorationIdentifier }
    let _: (UIView, String?) -> Void = { $0.restorationIdentifier = $1 }
    r.record("compiled", true)
}
