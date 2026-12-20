// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UINavigationItem? = { UINavigationItem(coder: $0) }
    r.record("compiled", true)
}
