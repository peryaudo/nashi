// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_contentUnavailableConfigurationState(_ r: Recorder) {
    let _: (UIViewController) -> UIContentUnavailableConfigurationState = { $0.contentUnavailableConfigurationState }
    r.record("compiled", true)
}
