// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class WindowTintLogRemoveInherited {
    var names: [String] = []
    var colors: [[Double]] = []
    var converted: [Bool] = []
}

@MainActor
private final class WindowTintWatcherRemoveInherited: UIView {
    var label = "?"
    var callbackLog: WindowTintLogRemoveInherited?
    override func tintColorDidChange() {
        super.tintColorDidChange()
        guard let callbackLog else { return }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let ok = tintColor?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
        callbackLog.names.append(label)
        callbackLog.colors.append([Double(red), Double(green), Double(blue), Double(alpha)])
        callbackLog.converted.append(ok)
    }
}

@MainActor
func probe_UIKit_UIView_tint_callbacks_window_remove_inherited(_ r: Recorder) {
    let log = WindowTintLogRemoveInherited()
    let w = UIWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
    let a = WindowTintWatcherRemoveInherited(), b = WindowTintWatcherRemoveInherited(), c = WindowTintWatcherRemoveInherited()
    a.label = "a"; b.label = "b"; c.label = "c"
    a.callbackLog = log; b.callbackLog = log; c.callbackLog = log
    w.tintColor = .blue
    a.tintColor = .red
    w.addSubview(a)
    b.addSubview(c)
    a.addSubview(b)
    log.names.removeAll()
    log.colors.removeAll()
    log.converted.removeAll()
    b.removeFromSuperview()
    r.record("order", log.names)
    r.record("converted", log.converted)
    r.record("colors", log.colors)
}
