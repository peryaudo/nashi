// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct PairScene: Scene {
    var body: some Scene {
        WindowGroup { EmptyView() }
        WindowGroup { Color.clear }
    }
}

@MainActor
func probe_SwiftUI_AppScene_scene_builder_pair(_ r: Recorder) {
    let first = WindowGroup { EmptyView() }
    let second = WindowGroup { Color.clear }
    let block = SceneBuilder.buildBlock(first, second)
    let scene = PairScene()
    r.record("isFirstType", type(of: block) == WindowGroup<EmptyView>.self)
    r.record("isSecondType", type(of: block) == WindowGroup<Color>.self)
    r.record("matchesSceneBody", type(of: block) == type(of: scene.body))
}
