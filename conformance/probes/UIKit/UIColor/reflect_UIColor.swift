// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_reflect_UIColor(_ r: Recorder) {
    r.record("type", String(reflecting: UIColor.self))
}
