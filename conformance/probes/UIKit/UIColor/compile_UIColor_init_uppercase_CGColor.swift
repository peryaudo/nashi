// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_uppercase_CGColor(_ r: Recorder) {
    let _: (CGColor) -> UIColor = UIColor.init(CGColor:)
    r.record("compiled", true)
}
