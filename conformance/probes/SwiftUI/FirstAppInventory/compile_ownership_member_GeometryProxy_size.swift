// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import CoreGraphics

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_GeometryProxy_size(_ r: Recorder) {
    let reference = { (proxy: SwiftUI.GeometryProxy) -> CoreGraphics.CGSize in proxy.size }
    _ = reference
    r.record("compiles", true)
}
