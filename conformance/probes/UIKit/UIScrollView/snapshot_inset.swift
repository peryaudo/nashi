// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_inset(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.addSubview(UIView(frame: CGRect(x: 10, y: 15, width: 20, height: 25)))
    v.addSubview(UIView(frame: CGRect(x: 80, y: 120, width: 30, height: 40)))
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.snapshot("structure", v, size: v.bounds.size)
}
