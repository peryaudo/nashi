// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_inset_infinity(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentInset = UIEdgeInsets(top: .infinity, left: 2, bottom: 3, right: 4)
    r.record("bits", [v.contentInset.top, v.contentInset.left, v.contentInset.bottom, v.contentInset.right].map { String(Double($0).bitPattern) })
}
