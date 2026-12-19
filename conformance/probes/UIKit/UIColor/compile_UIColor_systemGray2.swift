// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_systemGray2(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.systemGray2 }
    r.record("compiled", true)
}
