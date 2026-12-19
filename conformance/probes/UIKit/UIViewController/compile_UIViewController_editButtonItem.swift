// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_editButtonItem(_ r: Recorder) {
    let _: (UIViewController) -> UIBarButtonItem = { $0.editButtonItem }
    r.record("compiled", true)
}
