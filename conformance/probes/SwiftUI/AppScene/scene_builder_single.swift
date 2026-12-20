// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct SingleScene: Scene {
    var body: WindowGroup<EmptyView> { WindowGroup { EmptyView() } }
}

@MainActor
func probe_SwiftUI_AppScene_scene_builder_single(_ r: Recorder) {
    let scene = SingleScene()
    let expression = SceneBuilder.buildExpression(scene)
    let block = SceneBuilder.buildBlock(expression)
    r.record("expressionPreservesType", type(of: expression) == SingleScene.self)
    r.record("blockPreservesType", type(of: block) == SingleScene.self)
    r.record("bodyType", type(of: scene.body) == WindowGroup<EmptyView>.self)
}
