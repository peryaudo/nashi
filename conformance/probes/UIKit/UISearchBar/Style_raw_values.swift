// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UISearchBar_Style_raw_values(_ r: Recorder) {
    r.record("default", UISearchBar.Style.default.rawValue)
    r.record("prominent", UISearchBar.Style.prominent.rawValue)
    r.record("minimal", UISearchBar.Style.minimal.rawValue)
}
