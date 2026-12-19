// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_tintColor_equal_override(_ r: Recorder) {
    func components(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return [r,g,b,a]
    }
    let a = UIView(), b = UIView(), c = UIView()
    a.tintColor = .red
    a.addSubview(b); a.addSubview(c)
    b.tintColor = .red
    a.tintColor = .blue
    r.record("explicit", components(b.tintColor)?.map { Double($0) })
    r.record("inherited", components(c.tintColor)?.map { Double($0) })
}
