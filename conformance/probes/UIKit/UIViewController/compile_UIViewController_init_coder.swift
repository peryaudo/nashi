// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UIViewController? = { UIViewController(coder: $0) }
    r.record("compiled", true)
}
