// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_PreviewTrait_fixedLayout_constraint(_ r: Recorder) {
    let reference = { () -> PreviewTrait<Preview.ViewTraits> in PreviewTrait<Preview.ViewTraits>.fixedLayout(width: 10, height: 20) }
    _ = reference
    r.record("compiles", true)
}
