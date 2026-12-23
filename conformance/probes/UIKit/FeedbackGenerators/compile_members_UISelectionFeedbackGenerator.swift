// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_members_UISelectionFeedbackGenerator(_ r: Recorder) {
    let _: (UISelectionFeedbackGenerator) -> UIFeedbackGenerator = { $0 }
    let _: () -> UISelectionFeedbackGenerator = { UISelectionFeedbackGenerator() }
    let _: (UIView) -> UISelectionFeedbackGenerator = { UISelectionFeedbackGenerator(view: $0) }
    let _: (UISelectionFeedbackGenerator) -> Void = { $0.selectionChanged() }
    let _: (UISelectionFeedbackGenerator, CGPoint) -> Void = { $0.selectionChanged(at: $1) }
    r.record("compiled", true)
}
