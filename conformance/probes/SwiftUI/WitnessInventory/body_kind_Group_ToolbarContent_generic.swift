// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_WitnessInventory_body_kind_Group_ToolbarContent_generic(_ r: Recorder) {
    func isNever<T: ToolbarContent>(_ type: T.Type) -> Bool {
        T.Body.self == Never.self
    }
    r.record("isNever", isNever(Group<ToolbarItem<Void, Text>>.self))
}
