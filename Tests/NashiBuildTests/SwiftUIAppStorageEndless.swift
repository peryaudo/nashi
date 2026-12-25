// SPDX-License-Identifier: Apache-2.0
// An app that evaluates without end, which the watch of a session's test must catch.
import Foundation
import SwiftUI

private struct Root: View {
    @AppStorage("endless", store: UserDefaults(suiteName: "nashi.tests.appstorage.endless")) private var count = 0

    var body: some View {
        let _ = NSLog("ROW evaluated")
        // A write during body evaluates the view again (SwiftUI/AppStorage, U10).
        count += 1
        return Text("\(count)")
    }
}

@main private struct EndlessApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
