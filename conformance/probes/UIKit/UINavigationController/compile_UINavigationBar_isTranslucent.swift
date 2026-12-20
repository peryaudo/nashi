// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_isTranslucent(_ r: Recorder) {
    let _: (UINavigationBar) -> Bool = { $0.isTranslucent }
    let _: (UINavigationBar, Bool) -> Void = { $0.isTranslucent = $1 }
    r.record("compiled", true)
}
