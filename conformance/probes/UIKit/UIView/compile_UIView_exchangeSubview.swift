// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_exchangeSubview(_ r: Recorder) {
    let _: (UIView, Int, Int) -> Void = { $0.exchangeSubview(at: $1, withSubviewAt: $2) }
    r.record("compiled", true)
}
