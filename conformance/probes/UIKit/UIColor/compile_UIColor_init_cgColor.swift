// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_init_cgColor(_ r: Recorder) {
    let _: (CGColor) -> UIColor = UIColor.init(cgColor:)
    r.record("compiled", true)
}
