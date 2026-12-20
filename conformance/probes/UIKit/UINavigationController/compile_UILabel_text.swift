// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UILabel_text(_ r: Recorder) {
    let _: (UILabel) -> String? = { $0.text }
    let _: (UILabel, String?) -> Void = { $0.text = $1 }
    r.record("compiled", true)
}
