// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_velvet_harbor_pebble(_ r: Recorder) {
    let holder = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let child = UIView(frame: CGRect(x: 12, y: 8, width: 64, height: 40))
    holder.addSubview(child)
    let item = UIBarButtonItem(customView: child)
    r.record("same", item.customView === child)
    r.record("stillAttached", child.superview === holder)
    r.record("frame", child.frame, as: .geometry)
    r.record("title", item.title)
    r.record("image", item.image != nil)
    r.record("width", item.width)
}
