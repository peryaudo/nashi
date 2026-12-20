// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_caption1(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .caption1)
    let compatible = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: nil)
    r.record("equal", font == compatible)
}
