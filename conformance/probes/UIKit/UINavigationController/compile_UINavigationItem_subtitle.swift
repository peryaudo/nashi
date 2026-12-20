// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_subtitle(_ r: Recorder) {
    let _: (UINavigationItem) -> String? = { $0.subtitle }
    let _: (UINavigationItem, String?) -> Void = { $0.subtitle = $1 }
    r.record("compiled", true)
}
