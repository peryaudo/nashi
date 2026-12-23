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
func probe_UIKit_UIBarButtonItem_Style_raw_value_domain(_ r: Recorder) {
    for raw in -8...16 {
        r.record("raw_\(raw)", styleName(UIBarButtonItem.Style(rawValue: raw)))
    }
    r.record("minimum", UIBarButtonItem.Style(rawValue: .min) != nil)
    r.record("maximum", UIBarButtonItem.Style(rawValue: .max) != nil)
}
