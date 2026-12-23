// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private struct Plain { let number: Int }

@MainActor
func probe_UIKit_UIBarButtonItem_target_value_type(_ r: Recorder) {
    var item: UIBarButtonItem?
    autoreleasepool {
        item = UIBarButtonItem(title: "T", style: .plain, target: Plain(number: 7), action: nil)
    }
    r.record("hasTarget", item?.target != nil)
}
