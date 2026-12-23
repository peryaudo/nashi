// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_back_button_vertical_adjustment_per_metrics(_ r: Recorder) {
    let item = UIBarButtonItem()
    let metrics: [(String, UIBarMetrics)] = [("regular", .default), ("compact", .compact), ("prompt", .defaultPrompt), ("compactPrompt", .compactPrompt)]
    for (name, m) in metrics { r.record("initial." + name, item.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    item.setBackButtonBackgroundVerticalPositionAdjustment(6, for: .compact)
    for (name, m) in metrics { r.record("compactSet." + name, item.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    item.setBackButtonBackgroundVerticalPositionAdjustment(-1.5, for: .default)
    for (name, m) in metrics { r.record("regularSet." + name, item.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    r.record("background", item.backgroundVerticalPositionAdjustment(for: .compact))
    let prompts = UIBarButtonItem()
    prompts.setBackButtonBackgroundVerticalPositionAdjustment(4, for: .defaultPrompt)
    for (name, m) in metrics { r.record("promptOnly." + name, prompts.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    prompts.setBackButtonBackgroundVerticalPositionAdjustment(-7, for: .compactPrompt)
    for (name, m) in metrics { r.record("bothPrompts." + name, prompts.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    for (first, prompt, base) in [("regularPair", UIBarMetrics.defaultPrompt, UIBarMetrics.default), ("compactPair", .compactPrompt, .compact)] {
        let ordered = UIBarButtonItem()
        ordered.setBackButtonBackgroundVerticalPositionAdjustment(2, for: prompt)
        for (name, m) in metrics { r.record(first + ".prompt." + name, ordered.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
        ordered.setBackButtonBackgroundVerticalPositionAdjustment(8, for: base)
        for (name, m) in metrics { r.record(first + ".base." + name, ordered.backButtonBackgroundVerticalPositionAdjustment(for: m)) }
    }
}
