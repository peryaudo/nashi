// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_init_without_view_reads_nil(_ r: Recorder) {
    r.record("impact", UIImpactFeedbackGenerator().view == nil)
    r.record("notification", UINotificationFeedbackGenerator().view == nil)
    r.record("selection", UISelectionFeedbackGenerator().view == nil)
    r.record("style_light", UIImpactFeedbackGenerator(style: .light).view == nil)
    r.record("style_medium", UIImpactFeedbackGenerator(style: .medium).view == nil)
    r.record("style_heavy", UIImpactFeedbackGenerator(style: .heavy).view == nil)
    r.record("style_soft", UIImpactFeedbackGenerator(style: .soft).view == nil)
    r.record("style_rigid", UIImpactFeedbackGenerator(style: .rigid).view == nil)
}
