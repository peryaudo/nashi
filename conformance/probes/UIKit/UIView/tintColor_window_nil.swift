// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIView_tintColor_window_nil(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
    func record(_ stage: String) {
        let color = window.tintColor
        r.record(stage + "Nil", color == nil)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let converted = color?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
        r.record(stage + "Converted", converted)
        r.record(stage + "RGBA", [Double(red), Double(green), Double(blue), Double(alpha)])
    }
    record("initial")
    window.tintColor = .red
    record("explicit")
    window.tintColor = nil
    record("cleared")
}
