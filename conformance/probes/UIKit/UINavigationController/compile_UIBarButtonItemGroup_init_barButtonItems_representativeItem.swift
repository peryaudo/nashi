// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarButtonItemGroup_init_barButtonItems_representativeItem(_ r: Recorder) {
    let _: ([UIBarButtonItem], UIBarButtonItem?) -> UIBarButtonItemGroup = { UIBarButtonItemGroup(barButtonItems: $0, representativeItem: $1) }
    r.record("compiled", true)
}
