// SPDX-License-Identifier: Apache-2.0
// Screens that keep still but for what one asks of them (test_still_screen_cost.py): a full screen of
// pictures, texts and buttons, and, with the argument `page`, a list whose row opens a turned cover that
// types a text beside a mark that changes without end. With `below`, a screen whose one text is scrolled
// out of sight, and with `styled`, one of texts of several styles, decorated texts and gradients. Each body that
// runs prints a line.
import SwiftUI
import UIKit

// Text of no meaning that wraps as Japanese does: kana and kanji in an order of arithmetic, with marks.
private let kanji: [Character] = ["山", "川", "空", "海", "雨", "風", "花", "木", "石", "道", "町", "駅", "橋", "船", "本", "紙"]

private func passage(_ start: Int) -> String {
    String((0..<200).map { index -> Character in
        let at = start * 61 + index
        if at % 41 == 40 { return "\u{3002}" }
        if at % 17 == 16 { return "\u{3001}" }
        if at % 5 == 0 { return kanji[at * 7 % kanji.count] }
        return Character(Unicode.Scalar(UInt32(0x3042 + at * 37 % 80))!)
    })
}

private func evaluated(_ name: String) {
    print("BODY \(name)")
    fflush(nil)
}

// Behind a screen: it fills the screen and gives the views in front of it no size.
private var backdrop: some View {
    Image("backdrop").resizable().scaledToFill().clipped().ignoresSafeArea()
}

private struct Still: View {
    var body: some View {
        let _ = evaluated("still")
        VStack(spacing: 10) {
            Image("badge").resizable().scaledToFit().frame(height: 72)
            VStack(spacing: 4) {
                Text("今日の読み物").font(.headline)
                Text("十の短い文章").font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.white.opacity(0.9)))
            .shadow(radius: 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(0..<10, id: \.self) { Text(passage($0)) }
                }
                .padding(8)
            }
            .frame(maxHeight: 220)
            .background(Color.white.opacity(0.85))
            ForEach(0..<4, id: \.self) { index in
                Button {
                } label: {
                    Text("ボタン\(index + 1)")
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(LinearGradient(colors: [.blue, .purple], startPoint: .leading,
                                                   endPoint: .trailing), in: RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.35), radius: 4, y: 2)
                }
            }
        }
        .padding()
        .background { backdrop }
    }
}

private struct Page: View {
    @State private var letters = 0
    @State private var start = Date()
    private let text = passage(0)

    var body: some View {
        let _ = evaluated("page \(letters)")
        HStack(alignment: .bottom) {
            Text(String(text.prefix(letters)))
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Color.white.opacity(0.85))
            TimelineView(.periodic(from: start, by: 0.3)) { context in
                let _ = evaluated("mark")
                Circle()
                    .fill(Int((context.date.timeIntervalSince(start) / 0.3).rounded()) % 2 == 0 ? Color.red : .blue)
                    .frame(width: 14, height: 14)
            }
        }
        .padding()
        .background { backdrop }
        .onAppear {
            turn(.landscapeRight)
            Task { @MainActor in
                while letters < text.count {
                    do { try await Task.sleep(for: .milliseconds(35)) } catch { return }
                    letters += 1
                }
            }
        }
    }
}

private struct Rows: View {
    @State private var shown = false

    var body: some View {
        let _ = evaluated("rows")
        NavigationStack {
            List {
                Button("読み始める") { shown = true }
            }
            .navigationTitle("目次")
        }
        .fullScreenCover(isPresented: $shown) { Page() }
    }
}

// Below the fold, a text in a gradient over a colored part, which has no drawing yet: it traps only where shown.
private struct BelowTheFold: View {
    var body: some View {
        let _ = evaluated("below")
        ScrollView {
            Color.clear.frame(height: 2000)
            (Text("red").foregroundColor(.red) + Text(" plain"))
                .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
        }
    }
}

// Texts of several styles, lines under and through texts, and gradients, over the whole of one.
private struct Styled: View {
    var body: some View {
        let _ = evaluated("styled")
        VStack(spacing: 8) {
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(0..<10, id: \.self) { index in
                        Text(passage(index).prefix(100)).bold()
                            + Text(passage(index).suffix(100)).italic().foregroundColor(.indigo).underline()
                    }
                }
                .padding(8)
            }
            .background(Color.white.opacity(0.85))
            Text("下線のある文").underline(color: .red).strikethrough()
            Text("色の移る文").font(.largeTitle)
                .foregroundStyle(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
        }
        .padding()
        .background { LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom).ignoresSafeArea() }
    }
}

private final class Delegate: NSObject, UIApplicationDelegate {
    static var orientations = UIInterfaceOrientationMask.portrait

    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        Delegate.orientations
    }
}

@MainActor private func turn(_ mask: UIInterfaceOrientationMask) {
    Delegate.orientations = mask
    guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
    scene.keyWindow?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
    scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
}

@main
private struct StillScreens: App {
    @UIApplicationDelegateAdaptor(Delegate.self) private var delegate

    var body: some Scene {
        WindowGroup {
            if CommandLine.arguments.contains("below") {
                BelowTheFold()
            } else if CommandLine.arguments.contains("styled") {
                Styled()
            } else if CommandLine.arguments.contains("page") {
                Rows()
            } else {
                TabView {
                    NavigationStack { Still() }
                        .tabItem { Image(systemName: "book"); Text("読む") }
                    Text("準備中")
                        .tabItem { Image(systemName: "gearshape"); Text("設定") }
                }
            }
        }
    }
}
