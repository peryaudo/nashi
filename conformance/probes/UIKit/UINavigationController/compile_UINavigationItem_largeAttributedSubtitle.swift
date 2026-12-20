// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_largeAttributedSubtitle(_ r: Recorder) {
    let _: (UINavigationItem) -> AttributedString? = { $0.largeAttributedSubtitle }
    let _: (UINavigationItem, AttributedString?) -> Void = { $0.largeAttributedSubtitle = $1 }
    r.record("compiled", true)
}
