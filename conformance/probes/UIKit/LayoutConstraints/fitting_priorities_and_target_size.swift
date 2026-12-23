// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
func probe_UIKit_LayoutConstraints_fitting_priorities_and_target_size(_ r: Recorder) {
    let container = UIView()
    container.translatesAutoresizingMaskIntoConstraints = false
    let a = box(container)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: container.leftAnchor, constant: 5),
        a.rightAnchor.constraint(equalTo: container.rightAnchor, constant: -5),
        a.topAnchor.constraint(equalTo: container.topAnchor, constant: 5),
        a.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -5),
        a.widthAnchor.constraint(greaterThanOrEqualToConstant: 50),
        a.widthAnchor.constraint(lessThanOrEqualToConstant: 200),
        a.heightAnchor.constraint(greaterThanOrEqualToConstant: 30),
        a.heightAnchor.constraint(lessThanOrEqualToConstant: 90)])
    let target = CGSize(width: 120, height: 70)
    let priorities: [(UILayoutPriority, UILayoutPriority)] = [
        (.required, .required), (.required, .fittingSizeLevel),
        (.fittingSizeLevel, .required), (.fittingSizeLevel, .fittingSizeLevel)]
    r.record("sizes", priorities.map { pair -> [Double] in
        let size = container.systemLayoutSizeFitting(target, withHorizontalFittingPriority: pair.0,
                                                     verticalFittingPriority: pair.1)
        return [Double(size.width), Double(size.height)]
    })
    let plain = container.systemLayoutSizeFitting(target)
    r.record("defaultPriorities", [Double(plain.width), Double(plain.height)])
    let compressed = container.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
    r.record("compressed", [Double(compressed.width), Double(compressed.height)])
    let expanded = container.systemLayoutSizeFitting(UIView.layoutFittingExpandedSize)
    r.record("expanded", [Double(expanded.width), Double(expanded.height)])
    r.record("frame", container.frame)
    func fit(_ target: CGSize, _ horizontal: UILayoutPriority, _ vertical: UILayoutPriority) -> [Double] {
        let size = container.systemLayoutSizeFitting(target, withHorizontalFittingPriority: horizontal,
                                                     verticalFittingPriority: vertical)
        return [Double(size.width), Double(size.height)]
    }
    let optional: [(UILayoutPriority, UILayoutPriority)] = [
        (.defaultHigh, .defaultHigh), (.defaultHigh, .fittingSizeLevel),
        (.fittingSizeLevel, .defaultHigh), (.fittingSizeLevel, .fittingSizeLevel)]
    r.record("belowRange", optional.map { fit(CGSize(width: 20, height: 20), $0.0, $0.1) })
    r.record("aboveRange", optional.map { fit(CGSize(width: 500, height: 300), $0.0, $0.1) })
    let width = a.widthAnchor.constraint(equalToConstant: 100)
    let height = a.heightAnchor.constraint(equalToConstant: 60)
    width.priority = .defaultLow
    height.priority = .defaultLow
    NSLayoutConstraint.activate([width, height])
    let wish = CGSize(width: 150, height: 85)
    r.record("preferred", priorities.map { fit(wish, $0.0, $0.1) })
    let around: [(UILayoutPriority, UILayoutPriority)] = [
        (UILayoutPriority(249), UILayoutPriority(251)), (UILayoutPriority(251), UILayoutPriority(249))]
    r.record("aroundPreference", around.map { fit(wish, $0.0, $0.1) })
    let oneArgument = container.systemLayoutSizeFitting(wish)
    r.record("oneArgumentPreferred", [Double(oneArgument.width), Double(oneArgument.height)])
}
