// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_darkGray(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.darkGray }
    r.record("compiled", true)
}
