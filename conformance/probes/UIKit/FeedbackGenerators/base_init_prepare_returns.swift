// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_base_init_prepare_returns(_ r: Recorder) {
    let generator = UIFeedbackGenerator()
    r.record("view_is_nil", generator.view == nil)
    generator.prepare()
    r.record("prepare_returned", true)
}
