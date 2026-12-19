// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_description(_ r: Recorder) {
    let value = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.record("description", String(describing: value))
    r.record("reflection", String(reflecting: value))
}
