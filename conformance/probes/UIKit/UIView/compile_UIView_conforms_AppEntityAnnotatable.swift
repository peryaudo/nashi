// SPDX-License-Identifier: Apache-2.0
import UIKit
import AppIntents
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_conforms_AppEntityAnnotatable(_ r: Recorder) {
    let viewType: Any.Type = UIView.self
    r.record("conforms", viewType is any AppEntityAnnotatable.Type)
}
