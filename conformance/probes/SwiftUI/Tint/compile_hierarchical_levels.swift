// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Tint_compile_hierarchical_levels(_ r: Recorder) {
    let levels: [HierarchicalShapeStyle] = [.tertiary, .quaternary, .quinary]
    r.record("compiles", levels.count)
}
