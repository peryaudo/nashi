// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_type_NavigationViewStyle(_ r: Recorder) {
    func require<T: NavigationViewStyle>(_ type: T.Type) {}
    let _: (any NavigationViewStyle).Type = (any NavigationViewStyle).self
    r.record("compiles", true)
}
