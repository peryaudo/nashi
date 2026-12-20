// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIWindow_Level_normal(_ r: Recorder) {
    let _: UIWindow.Level = UIWindow.Level.normal
    r.record("compiles", true)
}
