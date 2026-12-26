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
        Color.clear.task {
            value = 1
            await Task.yield()
            value = 2
        }
    }
}

@MainActor
func probe_SwiftUI_ViewTask_compile_View_task(_ r: Recorder) {
    let reference = {
        let view = Color.clear
        let journal = Holder()
        let _: any View = view.task { }
        let _: any View = view.task(priority: .low) { }
        let _: any View = view.task(name: "plain") { }
        let _: any View = view.task(name: nil, priority: .background) { await Task.yield() }
        let _: any View = view.task(name: "named", priority: .high, file: "file", line: 3) { }
        let _: any View = view.task(journal.run)
        let _: any View = view.task(priority: .utility, journal.run)
    }
    _ = reference
    _ = Writer().body
    r.record("compiles", true)
}
