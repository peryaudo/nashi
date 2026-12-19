// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_nibName(_ r: Recorder) {
    let _: (UIViewController) -> String? = { $0.nibName }
    r.record("compiled", true)
}
