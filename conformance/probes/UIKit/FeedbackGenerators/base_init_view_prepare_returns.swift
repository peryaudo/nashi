// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FeedbackGenerators_base_init_view_prepare_returns(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
    let generator = UIFeedbackGenerator(view: view)
    r.record("view_is_argument", generator.view === view)
    generator.prepare()
    r.record("prepare_returned", true)
}
