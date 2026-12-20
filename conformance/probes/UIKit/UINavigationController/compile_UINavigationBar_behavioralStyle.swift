// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_behavioralStyle(_ r: Recorder) {
    let _: (UINavigationBar) -> UIBehavioralStyle = { $0.behavioralStyle }
    r.record("compiled", true)
}
