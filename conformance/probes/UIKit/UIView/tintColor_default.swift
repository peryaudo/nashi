// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_tintColor_default(_ r: Recorder) {
    func components(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return [r,g,b,a]
    }
    let v = UIView()
    r.record("detached", components(v.tintColor)?.map { Double($0) })
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    w.addSubview(v)
    r.record("attached", components(v.tintColor)?.map { Double($0) })
}
