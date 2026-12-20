// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_extraLargeTitle2(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .extraLargeTitle2)
    let compatible = UIFont.preferredFont(forTextStyle: .extraLargeTitle2, compatibleWith: nil)
    r.record("equal", font == compatible)
}
