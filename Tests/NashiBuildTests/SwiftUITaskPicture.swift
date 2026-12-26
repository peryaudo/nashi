// SPDX-License-Identifier: Apache-2.0
// A screen that loads by `task`, with a load that never ends and one that outlasts an input's window
// (docs/spec/SwiftUI/ViewTask.md, "What Nashi must do", R3). "loaded" and "unloaded" start no task.
import SwiftUI

private struct Root: View {
    let tasks: Bool
    @State var page: String
    @State var keyed: String
    @State var late: String
    @State private var key = 1

    var body: some View {
        VStack(spacing: 20) {
            Text(page)
            Text(keyed)
            Text(late)
        }
        .modifier(Loads(tasks: tasks, page: $page, keyed: $keyed, late: $late, key: $key))
        .contentShape(Rectangle())
        .onTapGesture { key += 1 }
    }
}

private struct Loads: ViewModifier {
    let tasks: Bool
    @Binding var page: String
    @Binding var keyed: String
    @Binding var late: String
    @Binding var key: Int
    // Written by an action and read by no view.
    @State private var seen = 0

    func body(content: Content) -> some View {
        if tasks {
            content
                .task {
                    try? await Task.sleep(for: .milliseconds(800))
                    page = "Page loaded"
                }
                .task(id: key) {
                    let asked = key
                    seen = asked
                    do { try await Task.sleep(for: .seconds(2)) } catch { return }
                    keyed = "Item \(asked) loaded"
                }
                .task {
                    do { try await Task.sleep(for: .seconds(60)) } catch { return }
                    late = "Late"
                }
                .task(priority: .low) {
                    for await _ in AsyncStream<Int>(unfolding: { try? await Task.sleep(for: .seconds(1)); return 0 }) {}
                }
        } else {
            content
        }
    }
}

@main private struct TaskPictureApp: App {
    var body: some Scene {
        WindowGroup {
            let arguments = CommandLine.arguments
            let loaded = arguments.contains("loaded")
            Root(tasks: !loaded && !arguments.contains("unloaded"),
                 page: loaded ? "Page loaded" : "Page",
                 keyed: loaded ? "Item \(arguments.contains("sixth") ? 6 : arguments.contains("second") ? 2 : 1) loaded" : "Item",
                 late: arguments.contains("late") ? "Late" : "Waiting")
        }
    }
}
