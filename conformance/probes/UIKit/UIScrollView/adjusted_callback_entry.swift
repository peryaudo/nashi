// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class InsetEntryWatcher: UIScrollView {
    var log: [[Double]] = []
    override func adjustedContentInsetDidChange() {
        super.adjustedContentInsetDidChange()
        log.append([adjustedContentInset.top, adjustedContentInset.left, adjustedContentInset.bottom, adjustedContentInset.right, contentOffset.x, contentOffset.y].map(Double.init))
    }
}

@MainActor
func probe_UIKit_UIScrollView_adjusted_callback_entry(_ r: Recorder) {
    let v = InsetEntryWatcher(frame: UIScreen.main.bounds)
    v.contentSize = CGSize(width: 600, height: 900)
    v.log.removeAll()
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.addSubview(v)
    window.isHidden = false
    defer { window.isHidden = true }
    window.layoutIfNeeded()
    r.record("entry", v.log)
}
