// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_sendable_capture(_ r: Recorder) {
    let color = UIColor(red: 0.3, green: 0.5, blue: 0.7, alpha: 0.9)
    let closure: @Sendable () -> UIColor = { color }
    r.record("identical", closure() === color)
}
