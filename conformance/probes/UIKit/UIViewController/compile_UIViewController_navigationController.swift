// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_navigationController(_ r: Recorder) {
    let _: (UIViewController) -> UINavigationController? = { $0.navigationController }
    r.record("compiled", true)
}
