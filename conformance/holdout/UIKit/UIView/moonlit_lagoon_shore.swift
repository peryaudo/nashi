// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

// Public sibling: backgroundColor_layer
@MainActor
func probe_UIKit_UIView_moonlit_lagoon_shore(_ r: Recorder) {
    func components(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b, alpha: &a) else { return nil }
        return [r,g,b,a]
    }
    let v = UIView()
    v.layer.backgroundColor = UIColor.blue.cgColor
    r.record("set", components(v.backgroundColor)?.map { Double($0) })
    v.layer.backgroundColor = nil
    r.record("clear", v.backgroundColor == nil)
}
