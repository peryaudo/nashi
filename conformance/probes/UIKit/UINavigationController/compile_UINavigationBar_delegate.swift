// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_delegate(_ r: Recorder) {
    let _: (UINavigationBar) -> (any UINavigationBarDelegate)? = { $0.delegate }
    let _: (UINavigationBar, (any UINavigationBarDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
