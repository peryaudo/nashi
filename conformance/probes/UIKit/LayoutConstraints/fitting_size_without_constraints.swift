// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_fitting_size_without_constraints(_ r: Recorder) {
    let view = stage(80, 60)
    let child = UIView(frame: CGRect(x: 10, y: 10, width: 200, height: 100))
    view.addSubview(child)
    for (key, target) in [("compressed", UIView.layoutFittingCompressedSize),
                          ("expanded", UIView.layoutFittingExpandedSize),
                          ("target", CGSize(width: 33, height: 44))] {
        let size = view.systemLayoutSizeFitting(target)
        r.record(key, [Double(size.width), Double(size.height)])
    }
    r.record("frame", view.frame)
}
