// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_default_initializer(_ r: Recorder) {
    let color = UIColor()
    let second = UIColor()
    r.record("identical", color === second)
}
