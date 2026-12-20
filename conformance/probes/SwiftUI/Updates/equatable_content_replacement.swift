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
func probe_SwiftUI_Updates_equatable_content_replacement(_ r: Recorder) {
    var wrapper = EquatableView(content: Sample(number: 3))
    r.record("original", wrapper.content.number)
    wrapper.content = Sample(number: 7)
    r.record("replacement", wrapper.content.number)
}
