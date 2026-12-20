// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_init_nibName_bundle(_ r: Recorder) {
    let _: (String?, Bundle?) -> UINavigationController = { UINavigationController(nibName: $0, bundle: $1) }
    r.record("compiled", true)
}
