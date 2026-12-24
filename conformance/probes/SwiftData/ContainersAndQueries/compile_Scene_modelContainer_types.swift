// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Row {
    var rank: Int = 0
    init() {}
}

@Model
private final class Extra {
    var number: Int = 0
    init() {}
}

@MainActor
func probe_SwiftData_ContainersAndQueries_compile_Scene_modelContainer_types(_ r: Recorder) {
    let check: @MainActor (WindowGroup<EmptyView>) -> Void = { target in
        _ = target.modelContainer(for: Row.self)
        _ = target.modelContainer(for: Row.self, inMemory: true, isAutosaveEnabled: false, isUndoEnabled: false,
                                  onSetup: { (_: Result<ModelContainer, any Error>) in })
        _ = target.modelContainer(for: [Row.self, Extra.self])
        _ = target.modelContainer(for: [Row.self, Extra.self], inMemory: true, isAutosaveEnabled: false,
                                  isUndoEnabled: false, onSetup: { (_: Result<ModelContainer, any Error>) in })
    }
    _ = check
    r.record("compiles", true)
}
