// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_backButtonTitle(_ r: Recorder) {
    let _: (UINavigationItem) -> String? = { $0.backButtonTitle }
    let _: (UINavigationItem, String?) -> Void = { $0.backButtonTitle = $1 }
    r.record("compiled", true)
}
