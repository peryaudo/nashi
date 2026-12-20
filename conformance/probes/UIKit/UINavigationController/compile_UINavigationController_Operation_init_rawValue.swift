// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_Operation_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UINavigationController.Operation? = { UINavigationController.Operation(rawValue: $0) }
    r.record("compiled", true)
}
