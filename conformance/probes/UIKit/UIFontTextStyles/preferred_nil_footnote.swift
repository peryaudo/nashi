// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_footnote(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .footnote)
    let compatible = UIFont.preferredFont(forTextStyle: .footnote, compatibleWith: nil)
    r.record("equal", font == compatible)
}
