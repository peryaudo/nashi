// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

func probe_UIKit_UIColor_named_color_empty(_ r: Recorder) {
    r.record("missing", UIColor(named: "") == nil)
}
