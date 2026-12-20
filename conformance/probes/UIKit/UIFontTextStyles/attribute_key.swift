// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_attribute_key(_ r: Recorder) {
    r.record("raw", NSAttributedString.Key.font.rawValue)
}
