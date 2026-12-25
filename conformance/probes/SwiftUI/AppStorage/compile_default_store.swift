// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit


private struct Modified: Scene {
    let store: UserDefaults
    var body: some Scene {
        WindowGroup { Color.clear }
            .defaultAppStorage(store)
    }
}

@MainActor
func probe_SwiftUI_AppStorage_compile_default_store(_ r: Recorder) {
    let reference: @MainActor (UserDefaults) -> Void = { store in
        let _: any View = Color.clear.defaultAppStorage(store)
        let _: any Scene = Modified(store: store)
    }
    _ = reference
    r.record("compiles", true)
}
