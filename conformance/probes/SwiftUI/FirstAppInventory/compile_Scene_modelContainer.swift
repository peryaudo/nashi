// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import SwiftData
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_Scene_modelContainer(_ r: Recorder) {
    @MainActor
    func reference<S: Scene>(_ scene: S, _ container: ModelContainer) -> some Scene {
        scene.modelContainer(container)
    }
    r.record("compiles", true)
}
