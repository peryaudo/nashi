// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_pinnedTrailingGroup(_ r: Recorder) {
    let _: (UINavigationItem) -> UIBarButtonItemGroup? = { $0.pinnedTrailingGroup }
    let _: (UINavigationItem, UIBarButtonItemGroup?) -> Void = { $0.pinnedTrailingGroup = $1 }
    r.record("compiled", true)
}
