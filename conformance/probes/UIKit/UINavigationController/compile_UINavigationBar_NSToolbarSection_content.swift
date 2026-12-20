// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_NSToolbarSection_content(_ r: Recorder) {
    let _: UINavigationBar.NSToolbarSection = .content
    r.record("compiled", true)
}
