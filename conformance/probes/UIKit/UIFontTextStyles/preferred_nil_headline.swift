// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_headline(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .headline)
    let compatible = UIFont.preferredFont(forTextStyle: .headline, compatibleWith: nil)
    r.record("equal", font == compatible)
}
