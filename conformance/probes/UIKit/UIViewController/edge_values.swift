// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_edge_values(_ r: Recorder) {
    func values(_ i: UIEdgeInsets) -> [Double] {
        [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
    }
    let a = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    r.record("values", [values(.zero), values(UIEdgeInsets()), values(a)])
    r.record("equal", [a == a, a == UIEdgeInsets(top: 0, left: 2, bottom: 3, right: 4), a == UIEdgeInsets(top: 1, left: 0, bottom: 3, right: 4), a == UIEdgeInsets(top: 1, left: 2, bottom: 0, right: 4), a == UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 0)])
    let nan = UIEdgeInsets(top: .nan, left: 0, bottom: 0, right: 0)
    r.record("boundary", [UIEdgeInsets(top: -0.0, left: 0, bottom: 0, right: 0) == .zero, nan == nan])
}
