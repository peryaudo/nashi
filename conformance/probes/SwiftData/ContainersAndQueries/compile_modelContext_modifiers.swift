// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftData_ContainersAndQueries_compile_modelContext_modifiers(_ r: Recorder) {
    let view: @MainActor (EmptyView, ModelContext) -> Void = { target, context in
        _ = target.modelContext(context)
    }
    let scene: @MainActor (WindowGroup<EmptyView>, ModelContext) -> Void = { target, context in
        _ = target.modelContext(context)
    }
    _ = view
    _ = scene
    r.record("compiles", true)
}
