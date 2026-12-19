// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_endEditing(_ r: Recorder) {
    let _: (UIView, Bool) -> Bool = { $0.endEditing($1) }
    r.record("compiled", true)
}
