// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_applicationFinishedRestoringState(_ r: Recorder) {
    let _: (UIViewController) -> Void = { $0.applicationFinishedRestoringState() }
    r.record("compiled", true)
}
