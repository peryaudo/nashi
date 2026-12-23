// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_can_open_relative_path(_ r: Recorder) {
    let url = URL(string: "docs/readme.txt")!
    r.record("canOpen", UIApplication.shared.canOpenURL(url))
}
