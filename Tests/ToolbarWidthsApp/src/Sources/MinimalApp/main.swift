// SPDX-License-Identifier: Apache-2.0
import UIKit
import SwiftUI
import Observation

// How wide the bars draw what stands around a button or a text (docs/spec/SwiftUI/Toolbars.md). Each
// screen is one arrangement; the frames of the labels are written out as text, and the shapes behind
// them are read from the window tree. Every text uses a font of the app's own.
private func face(_ size: CGFloat) -> Font { .custom("LiberationSans", fixedSize: size) }

@Observable private final class Frames {
    var values: [String: CGRect] = [:]
    var text: String {
        values.keys.sorted().map { key in
            let rect = values[key]!
            return String(format: "%@ %.3f %.3f %.3f %.3f", key, rect.minX, rect.minY, rect.width, rect.height)
        }.joined(separator: "; ")
    }
}

private struct Marker: View {
    let frames: Frames
    let key: String
    var body: some View {
        GeometryReader { proxy in
            Color.clear.onChange(of: proxy.frame(in: .global), initial: true) { _, rect in
                frames.values[key] = rect
            }
        }
    }
}

private struct Report: View {
    let frames: Frames
    var body: some View { Text(frames.text).font(face(10)) }
}

private struct Root: View {
    @State private var index = 0
    @State private var frames = Frames()

    private func label(_ key: String, _ text: String, _ size: CGFloat) -> some View {
        Text(text).font(face(size)).background(Marker(frames: frames, key: key))
    }

    private func button(_ key: String, _ text: String, _ size: CGFloat) -> some View {
        Button {} label: { label(key, text, size) }
    }

    private func link(_ key: String, _ text: String, _ size: CGFloat) -> some View {
        NavigationLink(destination: Color.clear) { label(key, text, size) }
    }

    private func symbol(_ key: String, _ name: String) -> some View {
        Button {} label: { Image(systemName: name).background(Marker(frames: frames, key: key)) }
    }

    private func ruler(_ text: String) -> some View {
        label("ruler " + text, text, 17).fixedSize()
    }

    private var rulers: some View {
        VStack(spacing: 0) {
            ruler("I")
            ruler("OK")
            ruler("Done")
            ruler("Cancel")
            ruler("A")
            ruler("Status")
            ruler("Updated just now")
            ruler("Add to Reading List")
            ruler("Add every one of these to the Reading List")
            ruler("A line of status text far too long for the bar it stands in")
        }
    }

    private func screen<Items: ToolbarContent>(@ToolbarContentBuilder _ items: () -> Items) -> some View {
        NavigationStack {
            VStack(spacing: 8) {
                Color.clear.frame(height: 160)
                Button("Next") {
                    frames = Frames()
                    index += 1
                }
                Text("screen \(index)")
                Report(frames: frames)
                if index == 0 { rulers }
                Spacer()
            }
            .ignoresSafeArea()
            .toolbar(content: items)
        }
        .id(index)
    }

    @ViewBuilder var body: some View {
        switch index {
        case 0:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "OK", 17) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "OK", 17) }
                ToolbarItem(placement: .bottomBar) { symbol("b0", "chevron.left") }
            }
        case 1:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "Cancel", 17) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "Done", 17) }
                ToolbarItem(placement: .bottomBar) { symbol("b0", "square.and.arrow.up") }
            }
        case 2:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "Add to Reading List", 17) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "I", 17) }
                ToolbarItem(placement: .bottomBar) { symbol("b0", "person.3") }
            }
        case 3:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "I", 17) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "Add to Reading List", 17) }
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); symbol("b1", "person.3") }
            }
        case 4:
            screen {
                ToolbarItem(placement: .topBarLeading) { button("lead", "Cancel", 17) }
                ToolbarItem(placement: .topBarTrailing) { button("trail", "OK", 17) }
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "square.and.arrow.up"); symbol("b1", "chevron.left"); symbol("b2", "person.3") }
            }
        case 5:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "Cancel", 24) }
                ToolbarItem(placement: .topBarTrailing) { button("trail", "Add to Reading List", 17) }
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); symbol("b1", "person.3") }
            }
        case 6:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "Cancel", 12) }
                ToolbarItem(placement: .topBarTrailing) { button("trail", "Cancel", 24) }
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "square.and.arrow.up"); Spacer(); symbol("b1", "chevron.left"); Spacer(); symbol("b2", "person.3") }
            }
        case 7:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "OK", 12) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "OK", 24) }
                ToolbarItem(placement: .bottomBar) { label("b0", "A", 17) }
            }
        case 8:
            screen {
                ToolbarItem(placement: .cancellationAction) { label("lead", "Cancel", 17) }
                ToolbarItem(placement: .topBarTrailing) { label("trail", "OK", 17) }
                ToolbarItem(placement: .bottomBar) { label("b0", "Status", 17) }
            }
        case 9:
            screen {
                ToolbarItemGroup(placement: .topBarTrailing) { button("trail0", "OK", 17); button("trail1", "Cancel", 17) }
                ToolbarItem(placement: .bottomBar) { label("b0", "Updated just now", 17) }
            }
        case 10:
            screen {
                ToolbarItem(placement: .cancellationAction) { symbol("lead", "chevron.left") }
                ToolbarItemGroup(placement: .topBarTrailing) { symbol("trail0", "square.and.arrow.up"); button("trail1", "Done", 17) }
                ToolbarItem(placement: .bottomBar) { label("b0", "A line of status text far too long for the bar it stands in", 17) }
            }
        case 11:
            screen {
                ToolbarItemGroup(placement: .topBarTrailing) { link("trail0", "Cancel", 17); label("trail1", "Status", 17) }
                ToolbarItemGroup(placement: .bottomBar) { Spacer(); label("b0", "Status", 17); Spacer() }
            }
        case 12:
            screen {
                ToolbarItemGroup(placement: .topBarTrailing) { button("trail0", "Cancel", 17); label("trail1", "Status", 17) }
                ToolbarItemGroup(placement: .bottomBar) { Spacer(); label("b0", "A line of status text far too long for the bar it stands in", 17); Spacer() }
            }
        case 13:
            screen {
                ToolbarItemGroup(placement: .topBarTrailing) { label("trail0", "Cancel", 17); label("trail1", "Status", 17) }
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); label("b1", "A", 17); Spacer(); symbol("b2", "person.3") }
            }
        case 14:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); label("b1", "Status", 17); Spacer(); symbol("b2", "person.3") }
            }
        case 15:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); label("b1", "Updated just now", 17); Spacer(); symbol("b2", "person.3") }
            }
        case 16:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); label("b1", "A line of status text far too long for the bar it stands in", 17); Spacer(); symbol("b2", "person.3") }
            }
        case 17:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); label("b1", "Status", 17); symbol("b2", "person.3") }
            }
        case 18:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); label("b1", "A line of status text far too long for the bar it stands in", 17); symbol("b2", "person.3") }
            }
        case 19:
            screen {
                ToolbarItem(placement: .bottomBar) { button("b0", "OK", 17) }
            }
        case 20:
            screen {
                ToolbarItem(placement: .bottomBar) { button("b0", "Cancel", 17) }
            }
        case 21:
            screen {
                ToolbarItem(placement: .bottomBar) { button("b0", "Add to Reading List", 17) }
            }
        case 22:
            screen {
                ToolbarItem(placement: .bottomBar) { button("b0", "A line of status text far too long for the bar it stands in", 17) }
            }
        case 23:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); button("b1", "Cancel", 17); Spacer(); symbol("b2", "person.3") }
            }
        case 24:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "chevron.left"); Spacer(); label("b1", "Status", 17) }
            }
        case 25:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { label("b0", "Status", 17); Spacer(); label("b1", "Updated just now", 17) }
            }
        case 26:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { button("b0", "OK", 17); button("b1", "Add to Reading List", 17) }
            }
        case 27:
            screen {
                ToolbarItemGroup(placement: .bottomBar) { symbol("b0", "square.and.arrow.up"); Spacer(); label("b1", "Status", 24); Spacer(); symbol("b2", "square.and.arrow.up") }
            }
        case 28:
            screen {
                ToolbarItem(placement: .bottomBar) { label("b0", "Status", 24) }
            }
        default:
            screen {
                ToolbarItem(placement: .cancellationAction) { button("lead", "Add every one of these to the Reading List", 17) }
                ToolbarItem(placement: .confirmationAction) { button("trail", "Add every one of these to the Reading List", 17) }
                ToolbarItemGroup(placement: .bottomBar) { label("b0", "Updated just now", 17); symbol("b1", "chevron.left") }
            }
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = UIHostingController(rootView: Root())
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(AppDelegate.self))
