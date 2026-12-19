// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_ViewLoading_init_wrappedValue(_ r: Recorder) {
    let _: (Int) -> UIViewController.ViewLoading<Int> = { UIViewController.ViewLoading<Int>(wrappedValue: $0) }
    r.record("compiled", true)
}
