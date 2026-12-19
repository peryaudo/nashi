// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_init(_ r: Recorder) {
    let _: () -> UIViewController = { UIViewController() }
    r.record("compiled", true)
}
