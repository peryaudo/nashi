// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
#if canImport(AppKit)
import AppKit
#endif

@MainActor
func probe_UIKit_UIView_compile_UIView_conforms_NSTouchBarProvider(_ r: Recorder) {
    #if canImport(AppKit)
    let viewType: Any.Type = UIView.self
    r.record("conforms", viewType is any NSTouchBarProvider.Type)
    #else
    r.record("canImportAppKit", false)
    #endif
}
