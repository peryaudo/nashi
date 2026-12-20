// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarButtonItem_init(_ r: Recorder) {
    let _: () -> UIBarButtonItem = { UIBarButtonItem() }
    r.record("compiled", true)
}
