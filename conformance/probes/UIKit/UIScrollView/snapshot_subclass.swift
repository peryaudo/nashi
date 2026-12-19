// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class SnapshotScroll: UIScrollView {}

@MainActor
func probe_UIKit_UIScrollView_snapshot_subclass(_ r: Recorder) {
    let v = SnapshotScroll(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.addSubview(UIView(frame: CGRect(x: 10, y: 15, width: 20, height: 25)))
    v.addSubview(UIView(frame: CGRect(x: 80, y: 120, width: 30, height: 40)))
    r.snapshot("structure", v, size: v.bounds.size)
}
