// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SizedView: UIView {
    var content = CGSize(width: 40, height: 20)
    override var intrinsicContentSize: CGSize { content }
}

@MainActor
private func sized(_ parent: UIView, _ width: CGFloat, _ height: CGFloat) -> SizedView {
    let view = SizedView(frame: .zero)
    view.content = CGSize(width: width, height: height)
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
func probe_UIKit_LayoutConstraints_saffron_redshank_inlet(_ r: Recorder) {
    let container = UIView()
    container.translatesAutoresizingMaskIntoConstraints = false
    let a = sized(container, 64, 28)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: container.leftAnchor, constant: 3),
        a.rightAnchor.constraint(equalTo: container.rightAnchor, constant: -11),
        a.topAnchor.constraint(equalTo: container.topAnchor, constant: 7),
        a.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -2)])
    let small = container.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    r.record("compressed", [Double(small.width), Double(small.height)])
    let fixed = container.systemLayoutSizeFitting(CGSize(width: 150, height: 0), withHorizontalFittingPriority: .required,
                                                  verticalFittingPriority: .fittingSizeLevel)
    r.record("fixedWidth", [Double(fixed.width), Double(fixed.height)])
    r.record("frame", container.frame)
}
