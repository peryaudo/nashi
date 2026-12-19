// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_setAnimationsEnabled(_ r: Recorder) {
    let _: (Bool) -> Void = { UIView.setAnimationsEnabled($0) }
    r.record("compiled", true)
}
