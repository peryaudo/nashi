// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBehavioralStyle_pad(_ r: Recorder) {
    let _: () -> UIBehavioralStyle = { UIBehavioralStyle.pad }
    r.record("compiled", true)
}
