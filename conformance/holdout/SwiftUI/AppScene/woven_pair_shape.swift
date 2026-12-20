// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct ReversePairScene: Scene {
    var body: some Scene {
        WindowGroup { Color.clear }
        WindowGroup { EmptyView() }
    }
}

@MainActor
func probe_SwiftUI_AppScene_woven_pair_shape(_ r: Recorder) {
    let first = WindowGroup { Color.clear }
    let second = WindowGroup { EmptyView() }
    let combined = SceneBuilder.buildBlock(first, second)
    r.record("first", type(of: combined) == WindowGroup<Color>.self)
    r.record("second", type(of: combined) == WindowGroup<EmptyView>.self)
    r.record("composed", type(of: combined) == type(of: ReversePairScene().body))
}
