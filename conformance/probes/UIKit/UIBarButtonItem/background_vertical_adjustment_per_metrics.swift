// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_background_vertical_adjustment_per_metrics(_ r: Recorder) {
    let item = UIBarButtonItem()
    let metrics: [(String, UIBarMetrics)] = [("regular", .default), ("compact", .compact), ("prompt", .defaultPrompt), ("compactPrompt", .compactPrompt)]
    for (name, m) in metrics { r.record("initial." + name, item.backgroundVerticalPositionAdjustment(for: m)) }
    item.setBackgroundVerticalPositionAdjustment(3.5, for: .default)
    for (name, m) in metrics { r.record("regularSet." + name, item.backgroundVerticalPositionAdjustment(for: m)) }
    item.setBackgroundVerticalPositionAdjustment(-2, for: .compact)
    for (name, m) in metrics { r.record("compactSet." + name, item.backgroundVerticalPositionAdjustment(for: m)) }
    r.record("backButton", item.backButtonBackgroundVerticalPositionAdjustment(for: .default))
    let prompts = UIBarButtonItem()
    prompts.setBackgroundVerticalPositionAdjustment(4, for: .defaultPrompt)
    for (name, m) in metrics { r.record("promptOnly." + name, prompts.backgroundVerticalPositionAdjustment(for: m)) }
    prompts.setBackgroundVerticalPositionAdjustment(-7, for: .compactPrompt)
    for (name, m) in metrics { r.record("bothPrompts." + name, prompts.backgroundVerticalPositionAdjustment(for: m)) }
    for (first, prompt, base) in [("regularPair", UIBarMetrics.defaultPrompt, UIBarMetrics.default), ("compactPair", .compactPrompt, .compact)] {
        let ordered = UIBarButtonItem()
        ordered.setBackgroundVerticalPositionAdjustment(2, for: prompt)
        for (name, m) in metrics { r.record(first + ".prompt." + name, ordered.backgroundVerticalPositionAdjustment(for: m)) }
        ordered.setBackgroundVerticalPositionAdjustment(8, for: base)
        for (name, m) in metrics { r.record(first + ".base." + name, ordered.backgroundVerticalPositionAdjustment(for: m)) }
    }
}
