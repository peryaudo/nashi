// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit
import CoreGraphics

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_ownership_member_GeometryReader_init_content_typed(_ r: Recorder) {
    let reference = {
        SwiftUI.GeometryReader(content: { (proxy: SwiftUI.GeometryProxy) in
            let _: CoreGraphics.CGSize = proxy.size
            return SwiftUI.EmptyView()
        })
    }
    _ = reference
    r.record("compiles", true)
}
