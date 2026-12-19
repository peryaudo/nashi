// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_lightGray(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.lightGray }
    r.record("compiled", true)
}
