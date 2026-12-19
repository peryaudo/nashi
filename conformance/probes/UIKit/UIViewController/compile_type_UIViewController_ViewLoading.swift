// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_type_UIViewController_ViewLoading(_ r: Recorder) {
    let _: UIViewController.ViewLoading<Int>.Type = UIViewController.ViewLoading<Int>.self
    r.record("compiled", true)
}
