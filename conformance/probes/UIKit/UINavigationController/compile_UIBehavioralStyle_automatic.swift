// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBehavioralStyle_automatic(_ r: Recorder) {
    let _: () -> UIBehavioralStyle = { UIBehavioralStyle.automatic }
    r.record("compiled", true)
}
