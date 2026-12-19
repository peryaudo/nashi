// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit
#if canImport(AppIntents)
import AppIntents
#endif

@MainActor
func probe_UIKit_UIView_compile_UIView_appEntityUIElementProvider(_ r: Recorder) {
    // The oracle compiler could import AppIntents but could not name the provider types.
    #if canImport(AppIntents)
    r.record("canImportAppIntents", true)
    #else
    r.record("canImportAppIntents", false)
    #endif
}
