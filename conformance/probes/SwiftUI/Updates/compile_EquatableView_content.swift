// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Sample: View, Equatable {
    let number: Int
    var body: some View { Color.clear }
}

@MainActor
func probe_SwiftUI_Updates_compile_EquatableView_content(_ r: Recorder) {
    let reference = {
        var wrapper = EquatableView(content: Sample(number: 1))
        let _: Sample = wrapper.content
        wrapper.content = Sample(number: 2)
    }
    _ = reference
    r.record("compiles", true)
}
