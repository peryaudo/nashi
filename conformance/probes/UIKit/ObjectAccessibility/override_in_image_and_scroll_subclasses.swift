// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SuffixedImageView: UIImageView {
    var log: [String] = []
    override var accessibilityLabel: String? {
        get { (super.accessibilityLabel ?? "none") + " (image)" }
        set {
            log.append(newValue ?? "nil")
            super.accessibilityLabel = newValue
        }
    }
}

private final class SuffixedScrollView: UIScrollView {
    var log: [String] = []
    override var accessibilityValue: String? {
        get { (super.accessibilityValue ?? "none") + " (scroll)" }
        set {
            log.append(newValue ?? "nil")
            super.accessibilityValue = newValue
        }
    }
}

@MainActor
func probe_UIKit_ObjectAccessibility_override_in_image_and_scroll_subclasses(_ r: Recorder) {
    let image = SuffixedImageView()
    let scroll = SuffixedScrollView()
    let views: [(String, NSObject)] = [("image", image), ("scroll", scroll)]
    for (key, view) in views {
        view.accessibilityLabel = "photo of " + key
        view.accessibilityValue = "page 3"
        r.record(key + ".label", view.accessibilityLabel)
        r.record(key + ".value", view.accessibilityValue)
    }
    r.record("imageLog", image.log)
    r.record("scrollLog", scroll.log)
}
