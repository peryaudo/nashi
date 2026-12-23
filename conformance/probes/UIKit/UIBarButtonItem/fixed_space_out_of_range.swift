// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_fixed_space_out_of_range(_ r: Recorder) {
    r.record("negative", UIBarButtonItem.fixedSpace(-5).width)
    r.record("infinite", UIBarButtonItem.fixedSpace(.infinity).width)
    r.record("nan", UIBarButtonItem.fixedSpace(.nan).width)
    r.record("huge", UIBarButtonItem.fixedSpace(1_000_000).width)
}
