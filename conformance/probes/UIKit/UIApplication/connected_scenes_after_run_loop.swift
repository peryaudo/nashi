// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_connected_scenes_after_run_loop(_ r: Recorder) {
    let before = UIApplication.shared.connectedScenes.first
    ProbeRunLoop.turn(3)
    let after = UIApplication.shared.connectedScenes.first
    r.record("present", before != nil)
    r.record("sameElement", before === after)
}
