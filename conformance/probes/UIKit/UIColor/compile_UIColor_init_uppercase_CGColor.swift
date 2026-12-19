// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_uppercase_CGColor(_ r: Recorder) {
    // The oracle compiler requires the lower-case spelling since Swift 3.
    let _: (CGColor) -> UIColor = { UIColor(cgColor: $0) }
    r.record("compiled", true)
}
