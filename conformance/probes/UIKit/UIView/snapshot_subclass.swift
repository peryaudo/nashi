// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
private final class TintLogSnapshotsubclass { var entries: [String] = [] }
@MainActor
private final class TintWatcherSnapshotsubclass: UIView {
    var label = "?"
    var log: TintLogSnapshotsubclass?
    override func tintColorDidChange() {
        super.tintColorDidChange()
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let ok = tintColor?.getRed(&red,green:&green,blue:&blue,alpha:&alpha) ?? false
        log?.entries.append(label + ":" + String(ok) + ":" + String(Int(red * 100)) + ":" + String(Int(green * 100)) + ":" + String(Int(blue * 100)))
    }
}

@MainActor
func probe_UIKit_UIView_snapshot_subclass(_ r: Recorder) {
    let root = UIView(frame: CGRect(x: 0,y: 0,width: 100,height: 100))
    let child = TintWatcherSnapshotsubclass(frame: CGRect(x: 10,y: 20,width: 50,height: 60))
    root.addSubview(child)
    r.snapshot("tree",root,size:CGSize(width:100,height:100))
}
