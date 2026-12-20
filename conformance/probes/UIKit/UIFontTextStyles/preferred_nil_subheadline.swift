// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_subheadline(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .subheadline)
    let compatible = UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: nil)
    r.record("equal", font == compatible)
}
