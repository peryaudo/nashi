// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_connected_scenes_same_element(_ r: Recorder) {
    let first = UIApplication.shared.connectedScenes
    let second = UIApplication.shared.connectedScenes
    r.record("equalSets", first == second)
    r.record("sameElement", first.first === second.first)
}
