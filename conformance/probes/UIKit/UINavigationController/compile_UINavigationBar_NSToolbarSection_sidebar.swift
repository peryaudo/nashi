// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_NSToolbarSection_sidebar(_ r: Recorder) {
    let _: UINavigationBar.NSToolbarSection = .sidebar
    r.record("compiled", true)
}
