// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_tint_inheritance(_ r: Recorder) {
    func rgba(_ c: UIColor?) -> [Double]? {
        guard let c else { return nil }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard c.getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
        return [red,green,blue,alpha].map { Double($0) }
    }
    let v = UIImageView(), root = UIView()
    r.record("fresh", rgba(v.tintColor))
    root.tintColor = .green
    root.addSubview(v)
    r.record("inherited", rgba(v.tintColor))
    v.tintColor = .red
    r.record("own", rgba(v.tintColor))
    v.tintColor = nil
    r.record("reset", rgba(v.tintColor))
}
