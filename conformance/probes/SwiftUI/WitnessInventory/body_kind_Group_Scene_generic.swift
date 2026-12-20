// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Group_Scene_generic(_ r: Recorder) {
    func isNever<T: Scene>(_ type: T.Type) -> Bool {
        T.Body.self == Never.self
    }
    r.record("isNever", isNever(Group<WindowGroup<Text>>.self))
}
