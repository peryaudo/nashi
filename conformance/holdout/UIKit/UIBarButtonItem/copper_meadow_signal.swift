// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_copper_meadow_signal(_ r: Recorder) {
    let portrait = UIImage()
    let single = UIBarButtonItem(image: portrait, style: .plain, target: nil, action: nil)
    let paired = UIBarButtonItem(image: portrait, landscapeImagePhone: portrait, style: .prominent, target: nil, action: nil)
    let bare = UIBarButtonItem(image: nil, landscapeImagePhone: nil, style: .plain, target: nil, action: nil)
    for (name, item) in [("single", single), ("paired", paired), ("bare", bare)] {
        r.record(name, [item.image === portrait, item.landscapeImagePhone === portrait, item.title != nil])
        r.record(name + ".style", item.style.rawValue)
        r.record(name + ".width", item.width)
    }
}
