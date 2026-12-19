// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class InsetWatcher: UIScrollView {
    var log: [[Double]] = []
    override func adjustedContentInsetDidChange() {
        super.adjustedContentInsetDidChange()
        log.append([adjustedContentInset.top, adjustedContentInset.left, adjustedContentInset.bottom, adjustedContentInset.right, contentOffset.x, contentOffset.y].map(Double.init))
    }
}

@MainActor
func probe_UIKit_UIScrollView_adjusted_callback(_ r: Recorder) {
    let v = InsetWatcher(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.log.removeAll()
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.record("changed", v.log)
    v.log.removeAll()
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.record("equal", v.log)
    v.log.removeAll()
    v.contentInsetAdjustmentBehavior = .never
    r.record("behavior", v.log)
    v.log.removeAll()
    v.contentInset = .zero
    r.record("never", v.log)
}
