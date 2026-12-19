// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_ViewLoading_init(_ r: Recorder) {
    let _: () -> UIViewController.ViewLoading<Int> = { UIViewController.ViewLoading<Int>() }
    r.record("compiled", true)
}
