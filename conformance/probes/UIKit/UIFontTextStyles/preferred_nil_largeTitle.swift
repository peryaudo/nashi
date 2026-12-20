// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_nil_largeTitle(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .largeTitle)
    let compatible = UIFont.preferredFont(forTextStyle: .largeTitle, compatibleWith: nil)
    r.record("equal", font == compatible)
}
