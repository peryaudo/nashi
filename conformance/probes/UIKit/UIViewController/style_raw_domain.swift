// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_style_raw_domain(_ r: Recorder) {
    let styles: [UIModalPresentationStyle] = [.automatic, .none, .fullScreen, .pageSheet, .formSheet, .currentContext, .custom, .overFullScreen, .overCurrentContext, .popover]
    let raw = styles.map { $0.rawValue }
    r.record("raw", raw)
    r.record("roundTrip", raw.map { UIModalPresentationStyle(rawValue: $0)?.rawValue })
    r.record("outside", [UIModalPresentationStyle(rawValue: raw.min()! - 1)?.rawValue, UIModalPresentationStyle(rawValue: raw.max()! + 1)?.rawValue])
}
