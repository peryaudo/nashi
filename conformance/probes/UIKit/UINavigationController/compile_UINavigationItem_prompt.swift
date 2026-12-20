// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_prompt(_ r: Recorder) {
    let _: (UINavigationItem) -> String? = { $0.prompt }
    let _: (UINavigationItem, String?) -> Void = { $0.prompt = $1 }
    r.record("compiled", true)
}
