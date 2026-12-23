// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_plum_hollow_sextant(_ r: Recorder) {
    let item = UIBarButtonItem.flexibleSpace()
    r.record("fresh", item.backgroundVerticalPositionAdjustment(for: .compactPrompt))
    item.setBackgroundVerticalPositionAdjustment(-9, for: .defaultPrompt)
    item.setBackButtonBackgroundVerticalPositionAdjustment(0.75, for: .compactPrompt)
    let metrics: [(String, UIBarMetrics)] = [("a", .default), ("b", .compact), ("c", .defaultPrompt), ("d", .compactPrompt)]
    for (name, m) in metrics {
        r.record("plain." + name, item.backgroundVerticalPositionAdjustment(for: m))
        r.record("back." + name, item.backButtonBackgroundVerticalPositionAdjustment(for: m))
    }
}
