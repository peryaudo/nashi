// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_storyboard(_ r: Recorder) {
    let _: (UIViewController) -> UIStoryboard? = { $0.storyboard }
    r.record("compiled", true)
}
