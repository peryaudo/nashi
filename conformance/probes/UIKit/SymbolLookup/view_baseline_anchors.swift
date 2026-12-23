// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_view_baseline_anchors(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func size(_ s: CGSize) -> [Any] { [num(s.width), num(s.height)] }
    func sym(_ name: String, _ c: UIImage.SymbolConfiguration? = nil) -> UIImage? {
        UIImage(systemName: name, withConfiguration: c)
    }
    for name in ["trash", "circle"] {
        for p in [17, 40] as [CGFloat] {
            let host = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
            let v = UIImageView(image: sym(name, UIImage.SymbolConfiguration(pointSize: p)))
            let first = UIView()
            let last = UIView()
            for view in [v, first, last] {
                view.translatesAutoresizingMaskIntoConstraints = false
                host.addSubview(view)
            }
            NSLayoutConstraint.activate([
                v.topAnchor.constraint(equalTo: host.topAnchor, constant: 50), v.leadingAnchor.constraint(equalTo: host.leadingAnchor, constant: 50),
                first.topAnchor.constraint(equalTo: v.firstBaselineAnchor), first.leadingAnchor.constraint(equalTo: host.leadingAnchor),
                first.widthAnchor.constraint(equalToConstant: 5), first.heightAnchor.constraint(equalToConstant: 5),
                last.topAnchor.constraint(equalTo: v.lastBaselineAnchor), last.leadingAnchor.constraint(equalTo: host.leadingAnchor),
                last.widthAnchor.constraint(equalToConstant: 5), last.heightAnchor.constraint(equalToConstant: 5)])
            host.layoutIfNeeded()
            let offset = v.image!.baselineOffsetFromBottom.map { num($0) } ?? "nil"
            r.record(name + String(Int(p)), [size(v.frame.size), num(first.frame.minY), num(last.frame.minY), offset] as [Any])
        }
    }
}
