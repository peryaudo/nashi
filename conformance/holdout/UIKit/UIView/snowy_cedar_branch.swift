// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class TintLogSnowycedarbranch { var entries: [String] = [] }
@MainActor
private final class TintWatcherSnowycedarbranch: UIView {
    var label = "?"
    var log: TintLogSnowycedarbranch?
    override func tintColorDidChange() {
        super.tintColorDidChange()
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let ok = tintColor?.getRed(&red,green:&green,blue:&blue,alpha:&alpha) ?? false
        log?.entries.append(label + ":" + String(ok) + ":" + String(Int(red * 100)) + ":" + String(Int(green * 100)) + ":" + String(Int(blue * 100)))
    }
}

// Public sibling: tint_callbacks_hidden
@MainActor
func probe_UIKit_UIView_snowy_cedar_branch(_ r: Recorder) {
    let log = TintLogSnowycedarbranch()
    let a = TintWatcherSnowycedarbranch(), b = TintWatcherSnowycedarbranch(), c = TintWatcherSnowycedarbranch()
    a.label = "a"; b.label = "b"; c.label = "c"
    a.log = log; b.log = log; c.log = log
    let w = UIWindow(frame: CGRect(x: 10,y: 20,width: 200,height: 300))
    a.tintColor = .red
    a.addSubview(b); b.addSubview(c)
    b.isHidden = true
    log.entries.removeAll()
    a.tintColor = .green
    r.record("events",log.entries)
}
