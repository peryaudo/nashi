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
func probe_SwiftUI_Updates_compile_EquatableView_init(_ r: Recorder) {
    let reference = {
        let _: EquatableView<Sample> = EquatableView(content: Sample(number: 1))
    }
    _ = reference
    r.record("compiles", true)
}
