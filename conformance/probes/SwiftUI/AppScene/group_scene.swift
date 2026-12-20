// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
private struct GroupScene: Scene {
    var body: some Scene {
        Group { WindowGroup { EmptyView() } }
    }
}

@MainActor
func probe_SwiftUI_AppScene_group_scene(_ r: Recorder) {
    let direct = Group { WindowGroup { EmptyView() } }
    let composed = GroupScene()
    r.record("groupType", type(of: direct) == Group<WindowGroup<EmptyView>>.self)
    r.record("bodyType", type(of: composed.body) == Group<WindowGroup<EmptyView>>.self)
}
