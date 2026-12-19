// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class TintLogTintcallbacksinherit { var entries: [String] = [] }
@MainActor
private final class TintWatcherTintcallbacksinherit: UIView {
    var label = "?"
    var log: TintLogTintcallbacksinherit?
    override func tintColorDidChange() {
        super.tintColorDidChange()
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let ok = tintColor?.getRed(&red,green:&green,blue:&blue,alpha:&alpha) ?? false
        log?.entries.append(label + ":" + String(ok) + ":" + String(Int(red * 100)) + ":" + String(Int(green * 100)) + ":" + String(Int(blue * 100)))
    }
}

@MainActor
func probe_UIKit_UIView_tint_callbacks_inherit(_ r: Recorder) {
    let log = TintLogTintcallbacksinherit()
    let a = TintWatcherTintcallbacksinherit(), b = TintWatcherTintcallbacksinherit(), c = TintWatcherTintcallbacksinherit()
    a.label = "a"; b.label = "b"; c.label = "c"
    a.log = log; b.log = log; c.log = log
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    a.tintColor = .red
    a.addSubview(b); b.addSubview(c)

    log.entries.removeAll()
    a.tintColor = .blue
    r.record("events",log.entries)
}
