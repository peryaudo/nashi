// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_Style_done_equality(_ r: Recorder) {
    let done = UIBarButtonItem.Style.done
    r.record("isPlain", done == .plain)
    r.record("isBordered", done == .bordered)
    r.record("isProminent", done == .prominent)
}
