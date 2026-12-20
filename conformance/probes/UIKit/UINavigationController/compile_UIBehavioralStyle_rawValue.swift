// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBehavioralStyle_rawValue(_ r: Recorder) {
    let _: (UIBehavioralStyle) -> UInt = { $0.rawValue }
    r.record("compiled", true)
}
