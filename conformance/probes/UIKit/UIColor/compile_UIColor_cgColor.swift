// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_cgColor(_ r: Recorder) {
    let _: (UIColor) -> CGColor = { $0.cgColor }
    r.record("compiled", true)
}
