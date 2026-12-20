// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_largeTitle(_ r: Recorder) {
    let _: (UINavigationItem) -> String? = { $0.largeTitle }
    let _: (UINavigationItem, String?) -> Void = { $0.largeTitle = $1 }
    r.record("compiled", true)
}
