// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ScrollPosition_compile_position_y_alone(_ r: Recorder) {
    let reference = {
        var position = ScrollPosition(idType: Int.self)
        position.scrollTo(y: 2)
    }
    _ = reference
    r.record("compiles", true)
}
