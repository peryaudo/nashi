// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_amber_thicket_whistle(_ r: Recorder) {
    let narrow = UIBarButtonItem.fixedSpace(3.75)
    let wide = UIBarButtonItem.fixedSpace(512)
    let below = UIBarButtonItem.fixedSpace(-0.5)
    let endless = UIBarButtonItem.fixedSpace(-.infinity)
    let stretch = UIBarButtonItem.flexibleSpace()
    for (name, item) in [("narrow", narrow), ("wide", wide), ("below", below), ("endless", endless), ("stretch", stretch)] {
        r.record(name + ".width", item.width)
        r.record(name + ".state", [item.title != nil, item.image != nil, item.isEnabled, item.customView != nil])
        r.record(name + ".style", item.style.rawValue)
    }
    r.record("separate", UIBarButtonItem.fixedSpace(3.75) !== narrow)
}
