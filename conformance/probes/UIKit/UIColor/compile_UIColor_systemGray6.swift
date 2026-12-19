// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_systemGray6(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.systemGray6 }
    r.record("compiled", true)
}
