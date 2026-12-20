// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_preferredBehavioralStyle(_ r: Recorder) {
    let _: (UINavigationBar) -> UIBehavioralStyle = { $0.preferredBehavioralStyle }
    let _: (UINavigationBar, UIBehavioralStyle) -> Void = { $0.preferredBehavioralStyle = $1 }
    r.record("compiled", true)
}
