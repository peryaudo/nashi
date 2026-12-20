// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_edge_mutation(_ r: Recorder) {
    var a = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    func values() -> [Double] { [Double(a.top), Double(a.left), Double(a.bottom), Double(a.right)] }
    a.top = -5
    r.record("top", values())
    a.left = 0
    r.record("left", values())
    a.bottom = 17
    r.record("bottom", values())
    a.right = -20
    r.record("right", values())
}
