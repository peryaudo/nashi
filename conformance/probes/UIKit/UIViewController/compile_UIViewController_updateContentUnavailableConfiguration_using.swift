// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_updateContentUnavailableConfiguration_using(_ r: Recorder) {
    let _: (UIViewController, UIContentUnavailableConfigurationState) -> Void = { $0.updateContentUnavailableConfiguration(using: $1) }
    r.record("compiled", true)
}
