// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_NSToolbarSection_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UINavigationBar.NSToolbarSection? = { UINavigationBar.NSToolbarSection(rawValue: $0) }
    r.record("compiled", true)
}
