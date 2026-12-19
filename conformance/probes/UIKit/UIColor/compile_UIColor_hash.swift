// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_hash(_ r: Recorder) {
    let _: (UIColor) -> Int = { $0.hash }
    r.record("compiled", true)
}
