// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_tintColor_inheritance(_ r: Recorder) {
    func components(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return [r,g,b,a]
    }
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    let a = UIView(), b = UIView(), c = UIView()
    w.tintColor = .red
    w.addSubview(a); a.addSubview(b); b.addSubview(c)
    r.record("inherited", components(c.tintColor)?.map { Double($0) })
    b.tintColor = .blue
    r.record("override", components(c.tintColor)?.map { Double($0) })
    b.tintColor = nil
    r.record("reset", components(c.tintColor)?.map { Double($0) })
    let other = UIView()
    other.tintColor = .green
    other.addSubview(c)
    r.record("moved", components(c.tintColor)?.map { Double($0) })
    c.removeFromSuperview()
    r.record("detached", components(c.tintColor)?.map { Double($0) })
}
