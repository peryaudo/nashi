// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_NavigationStack_compile_geometry_proxy_insets(_ r: Recorder) {
    let reference: (GeometryProxy) -> EdgeInsets = { $0.safeAreaInsets }
    _ = reference
    r.record("compiles", true)
}
