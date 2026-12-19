// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_init_nibName_bundle(_ r: Recorder) {
    let _: (String?, Bundle?) -> UIViewController = { UIViewController(nibName: $0, bundle: $1) }
    r.record("compiled", true)
}
