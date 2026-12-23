// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit

// A progress view alone for three seconds, then a searchable list with a toolbar button. Prints, with the
// milliseconds since launch, each change of the accessibility value and of the search field's image.
@MainActor
enum ClientLog {
    static let start = ContinuousClock.now
    private static var poller: Timer?
    private static var lastImage = ""

    static func line(_ text: String) {
        let parts = (ContinuousClock.now - start).components
        let milliseconds = Double(parts.seconds) * 1000 + Double(parts.attoseconds) / 1e15
        print("NASHI_CLIENT: \(String(format: "%.3f", milliseconds)) \(text)")
        fflush(nil)
    }

    static func poll() {
        guard poller == nil else { return }
        let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { _ in
            MainActor.assumeIsolated {
                let image = searchImage()
                if image != lastImage {
                    lastImage = image
                    line(image)
                }
            }
        }
        poller = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private static func descendants(_ view: UIView) -> [UIView] {
        [view] + view.subviews.flatMap { descendants($0) }
    }

    private static func searchImage() -> String {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        let fields = windows.flatMap { descendants($0) }.compactMap { $0 as? UISearchTextField }
        guard let field = fields.first else { return "no search field" }
        guard let image = descendants(field).compactMap({ $0 as? UIImageView }).first else { return "no image" }
        let size = image.bounds.size
        return String(format: "image %.6f x %.6f", Double(size.width), Double(size.height))
    }
}

// A view of its own, so that the screen does not depend on the value.
struct AccessibilityLog: View {
    @Environment(\.accessibilityEnabled) private var enabled

    var body: some View {
        Color.clear
            .onChange(of: enabled, initial: true) { ClientLog.line("accessibility enabled is \(enabled)") }
    }
}

struct TreesScreen: View {
    @State private var loaded = false
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            content
                .background { AccessibilityLog() }
        }
    }

    @ViewBuilder private var content: some View {
        if loaded {
            List {
                Text("Alder")
                Text("Birch")
                Text("Cedar")
            }
            .searchable(text: $searchText)
            .navigationTitle("Trees")
            .toolbar {
                ToolbarItem {
                    Button(action: {}) { Text("Add") }
                }
            }
            .onAppear { ClientLog.line("the list appeared") }
        } else {
            ProgressView()
                .onAppear {
                    ClientLog.line("the progress view appeared")
                    Task { await load() }
                }
        }
    }

    private func load() async {
        do {
            try await Task.sleep(for: .seconds(3))
        } catch {
            fatalError("The wait was cancelled: \(error)")
        }
        ClientLog.line("the load ended")
        loaded = true
    }
}

@main
struct ClientArrivesApp: App {
    init() {
        _ = ClientLog.start
    }

    var body: some Scene {
        WindowGroup {
            TreesScreen()
                .onAppear { ClientLog.poll() }
        }
    }
}
