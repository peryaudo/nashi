// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_tab(_ r: Recorder) {
    let _: (UIViewController) -> UITab? = { $0.tab }
    r.record("compiled", true)
}
