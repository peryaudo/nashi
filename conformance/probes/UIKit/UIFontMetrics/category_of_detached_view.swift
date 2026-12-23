// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIFontMetrics_category_of_detached_view(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    r.record("category", view.traitCollection.preferredContentSizeCategory.rawValue)
}
