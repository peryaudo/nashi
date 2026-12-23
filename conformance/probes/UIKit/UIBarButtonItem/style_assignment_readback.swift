// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private func styleName(_ s: UIBarButtonItem.Style?) -> String? {
    guard let s else { return nil }
    if s == .plain { return "plain" }
    if s == .prominent { return "prominent" }
    if s == .bordered { return "bordered" }
    return "other"
}

@MainActor
func probe_UIKit_UIBarButtonItem_style_assignment_readback(_ r: Recorder) {
    let item = UIBarButtonItem(title: "Go", style: .plain, target: nil, action: nil)
    for (name, style) in [("done", UIBarButtonItem.Style.done), ("bordered", .bordered), ("prominent", .prominent), ("plain", .plain)] {
        item.style = style
        r.record(name, styleName(item.style))
        r.record(name + ".isDone", item.style == .done)
    }
}
