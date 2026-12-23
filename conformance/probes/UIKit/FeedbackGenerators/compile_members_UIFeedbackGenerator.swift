// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_compile_members_UIFeedbackGenerator(_ r: Recorder) {
    let _: (UIFeedbackGenerator) -> NSObject = { $0 }
    let _: (UIView) -> UIFeedbackGenerator = { UIFeedbackGenerator(view: $0) }
    let _: (UIFeedbackGenerator) -> Void = { $0.prepare() }
    let _: (UIFeedbackGenerator) -> UIView? = { $0.view }
    let _: (UIFeedbackGenerator, UIView?) -> Void = { $0.willMove(to: $1) }
    let _: (UIFeedbackGenerator, UIView?) -> Void = { $0.didMove(to: $1) }
    r.record("compiled", true)
}
