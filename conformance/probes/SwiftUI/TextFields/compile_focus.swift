// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
func probe_SwiftUI_TextFields_compile_focus(_ r: Recorder) {
    struct Owner: View {
        enum Spot: Hashable { case one, two }
        @FocusState private var flag: Bool
        @FocusState private var spot: Spot?
        var body: some View {
            let binding: FocusState<Bool>.Binding = $flag
            let value: Bool = binding.wrappedValue
            let again: FocusState<Bool>.Binding = binding.projectedValue
            _ = value
            return VStack {
                Text("A").focused(again)
                Text("B").focused($spot, equals: .one)
            }
        }
    }
    _ = Owner()
    r.record("compiles", true)
}
