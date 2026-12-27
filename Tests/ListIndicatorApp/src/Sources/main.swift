// SPDX-License-Identifier: Apache-2.0
// An app of the item SwiftUI/ListIndicator. It writes each settled state of its scroll views: the
// window, the content offset, the adjusted insets and the frames of the indicators.
import SwiftUI
import UIKit

// What the app answers when the system asks which way its screen may stand.
@MainActor var allowed = UIInterfaceOrientationMask.allButUpsideDown

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        allowed
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func text(_ values: [CGFloat]) -> String {
    values.map { String((Double($0) * 1000).rounded() / 1000) }.joined(separator: " ")
}

@MainActor
private final class Watch {
    private var seen = ""
    private var written = ""

    func tick() {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        guard let window = scene?.windows.first else { return }
        var lines = ["window \(text([window.bounds.width, window.bounds.height]))"]
        for case let scroll as UIScrollView in descendants(window) where scroll.window != nil {
            let frame = scroll.convert(scroll.bounds, to: nil)
            let offset = scroll.contentOffset
            let inset = scroll.adjustedContentInset
            let marks = scroll.subviews.map(\.frame).filter { abs($0.width - 3) < 0.5 && $0.height >= 3 }
            lines.append("scroll at \(text([frame.minX - offset.x, frame.minY - offset.y, frame.width, frame.height]))"
                + " offset \(text([offset.x, offset.y]))"
                + " inset \(text([inset.top, inset.left, inset.bottom, inset.right]))"
                + " content \(text([scroll.contentSize.width, scroll.contentSize.height]))"
                + " marks \(marks.map { text([$0.minX, $0.minY, $0.width, $0.height]) }.joined(separator: ", "))")
        }
        let now = lines.joined(separator: "\n")
        // A state is written once it has stood for two ticks, so that no state on the way is.
        if now == seen, now != written {
            written = now
            for line in lines { print("Indicator: " + line) }
        }
        seen = now
    }
}

@MainActor
private func turn(_ mask: UIInterfaceOrientationMask) {
    allowed = mask
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    var controller = scene?.windows.first?.rootViewController
    while let current = controller {
        current.setNeedsUpdateOfSupportedInterfaceOrientations()
        controller = current.presentedViewController
    }
    scene?.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { error in
        print("Indicator: refused \((error as NSError).code)")
    }
}

struct Rows: View {
    var body: some View {
        ForEach(0..<30) { index in
            Text("Row \(index)")
        }
    }
}

struct Cover: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            Button("Close") {
                turn(.portrait)
                dismiss()
            }
            ScrollView {
                VStack {
                    Rows()
                }
                .frame(maxWidth: .infinity)
            }
        }
        // Asked once the presentation is over: a request made as the cover appears did not turn the
        // simulator (SwiftUI/List/indicator_turning_cover).
        .onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { turn(.landscapeRight) } }
    }
}

struct Root: View {
    @State private var covered = false
    @State private var landscape = false
    @State private var selection = 0

    var body: some View {
        TabView(selection: $selection) {
            Tab("List", systemImage: "star", value: 0) {
                List {
                    Rows()
                }
                .contentMargins(.top, 24, for: .scrollContent)
                .safeAreaInset(edge: .top) {
                    Color.clear.frame(height: 40)
                }
            }
            Tab("Form", systemImage: "heart", value: 1) {
                NavigationStack {
                    Form {
                        Rows()
                    }
                    .navigationTitle("Settings")
                }
            }
            Tab("Scroll", systemImage: "bell", value: 2) {
                ScrollView {
                    VStack {
                        Rows()
                        Rows()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            HStack {
                if selection == 0 {
                    Button("Cover") { covered = true }
                }
                Button(landscape ? "Turn Portrait" : "Turn Landscape") {
                    landscape.toggle()
                    turn(landscape ? .landscapeRight : .portrait)
                }
            }
            .buttonStyle(.borderedProminent)
            .padding(.trailing)
        }
        .fullScreenCover(isPresented: $covered) {
            Cover()
        }
    }
}

struct ListIndicatorApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        WindowGroup { Root() }
    }
}

setvbuf(stdout, nil, _IOLBF, 0)
MainActor.assumeIsolated {
    let watch = Watch()
    let timer = Timer(timeInterval: 0.25, repeats: true) { _ in
        MainActor.assumeIsolated { watch.tick() }
    }
    RunLoop.main.add(timer, forMode: .common)
}
ListIndicatorApp.main()
