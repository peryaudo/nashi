// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private actor Holder {
    func run() async {}
}

private struct Writer: View {
    @State private var value = 0
    var body: some View {
        Color.clear.task(id: value) {
            if value == 0 { value = 1 }
        }
    }
}

@MainActor
func probe_SwiftUI_ViewTask_compile_View_task_id(_ r: Recorder) {
    let reference = {
        let view = Color.clear
        let holder = Holder()
        let _: any View = view.task(id: 1) { }
        let _: any View = view.task(id: "a", priority: .low) { }
        let _: any View = view.task(id: Optional<Int>.none, name: "plain") { }
        let _: any View = view.task(id: true, name: nil, priority: .background) { await Task.yield() }
        let _: any View = view.task(id: 2.5, name: "named", priority: .high, file: "file", line: 3) { }
        let _: any View = view.task(id: 1, holder.run)
    }
    _ = reference
    _ = Writer().body
    r.record("compiles", true)
}
