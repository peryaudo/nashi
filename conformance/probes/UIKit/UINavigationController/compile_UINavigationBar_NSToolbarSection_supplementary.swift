// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_NSToolbarSection_supplementary(_ r: Recorder) {
    let _: UINavigationBar.NSToolbarSection = .supplementary
    r.record("compiled", true)
}
