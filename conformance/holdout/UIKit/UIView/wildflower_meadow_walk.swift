// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: backgroundColor_storage
@MainActor
func probe_UIKit_UIView_wildflower_meadow_walk(_ r: Recorder) {
    func components(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return [r,g,b,a]
    }
    let v = UIView()
    for (i,c) in [UIColor(red: 0.3, green: 0.6, blue: 0.7, alpha: 0.6), UIColor(white: 0.35, alpha: 0.8)].enumerated() {
        v.backgroundColor = c
        r.record("identity"+String(i), v.backgroundColor === c)
        r.record("view"+String(i), components(v.backgroundColor)?.map { Double($0) })
        r.record("layer"+String(i), v.layer.backgroundColor?.components?.map { Double($0) })
    }
    v.backgroundColor = nil
    r.record("cleared", v.layer.backgroundColor == nil && v.backgroundColor == nil)
}
