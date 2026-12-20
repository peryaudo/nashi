// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_currentNSToolbarSection(_ r: Recorder) {
    let _: (UINavigationBar) -> UINavigationBar.NSToolbarSection = { $0.currentNSToolbarSection }
    r.record("compiled", true)
}
