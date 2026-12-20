// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UILabel_font(_ r: Recorder) {
    let _: (UILabel) -> UIFont? = { $0.font }
    let _: (UILabel, UIFont?) -> Void = { $0.font = $1 }
    r.record("compiled", true)
}
