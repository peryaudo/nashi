// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_compile_UIColor_brown(_ r: Recorder) {
    let _: () -> UIColor = { UIColor.brown }
    r.record("compiled", true)
}
