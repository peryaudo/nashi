// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_type_UILabel(_ r: Recorder) {
    let _: UILabel.Type = UILabel.self
    r.record("compiled", true)
}
