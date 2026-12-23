// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_can_open_unknown_scheme_capitals(_ r: Recorder) {
    let url = URL(string: "NASHI-NOBODY://item/1")!
    r.record("canOpen", UIApplication.shared.canOpenURL(url))
}
