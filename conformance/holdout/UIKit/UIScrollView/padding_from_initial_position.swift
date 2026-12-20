// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_padding_from_initial_position(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentInset = UIEdgeInsets(top: 14, left: 21, bottom: 37, right: 45)
    r.record("afterInset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInset = .zero
    r.record("afterReset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
