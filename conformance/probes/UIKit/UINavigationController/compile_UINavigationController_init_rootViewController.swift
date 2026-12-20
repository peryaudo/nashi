// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_init_rootViewController(_ r: Recorder) {
    let _: (UIViewController) -> UINavigationController = { UINavigationController(rootViewController: $0) }
    r.record("compiled", true)
}
