// SPDX-License-Identifier: Apache-2.0
// A pushed list whose rows fit, touched and then covered by a sheet (UIKit/UIScrollView memo S31).
import UIKit
import SwiftUI

private struct Detail: View {
    @State private var covered = false

    var body: some View {
        List {
            Section(header: Text("Rows")) {
                Text("Plain row")
                Text("Second row")
                Text("Third row")
            }
        }
        .listStyle(.grouped)
        .navigationTitle("Detail")
        .toolbar {
            ToolbarItem {
                Button(action: { covered = true }, label: { Text("Open") })
            }
        }
        .sheet(isPresented: $covered) {
            NavigationStack {
                Color(UIColor.blue)
                    .navigationTitle("Sheet")
                    .toolbar {
                        ToolbarItem {
                            Button(action: { covered = false }, label: { Text("Close") })
                        }
                    }
            }
        }
    }
}

private struct Root: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Open detail") { Detail() }
            }
            .navigationTitle("Lists")
        }
    }
}

@MainActor
final class IndicatorAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(IndicatorAppDelegate.self))
