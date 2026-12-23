// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_cedar_lagoon_kettle(_ r: Recorder) {
    let item = UIBarButtonItem(barButtonSystemItem: .camera, target: nil, action: nil)
    item.width = -12.5
    r.record("negative", item.width)
    item.width = 0.125
    r.record("fraction", item.width)
    item.title = "Shoot"
    r.record("title", item.title)
    item.style = .done
    r.record("isProminent", item.style == .prominent)
    r.record("style", item.style.rawValue)
    item.title = nil
    r.record("cleared", item.title)
    r.record("widthKept", item.width)
}
