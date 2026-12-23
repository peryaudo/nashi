// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIBarButtonItem_Style_raw_values(_ r: Recorder) {
    r.record("plain", UIBarButtonItem.Style.plain.rawValue)
    r.record("bordered", UIBarButtonItem.Style.bordered.rawValue)
    r.record("done", UIBarButtonItem.Style.done.rawValue)
    r.record("prominent", UIBarButtonItem.Style.prominent.rawValue)
}
