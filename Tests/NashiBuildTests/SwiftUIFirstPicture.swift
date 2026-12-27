// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import Glibc

private func mark(_ event: String) {
    let line = "FirstPicture \(event)\n"
    _ = line.withCString { write(STDERR_FILENO, $0, strlen($0)) }
}

@main
struct FirstPicture: App {
    init() { mark("init") }

    var body: some Scene {
        WindowGroup {
            TitleScreen()
        }
    }
}

private struct TitleScreen: View {
    var body: some View {
        let _ = mark("body")
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("Night Market").font(.largeTitle)
                Image("poster").resizable().frame(width: 320, height: 360)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .white.opacity(0.25), radius: 10)
                ForEach(0..<3) { row in
                    HStack(spacing: 12) {
                        ForEach(0..<4) { column in
                            Image("tile-\(row * 4 + column)").resizable()
                                .frame(width: 68, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
                Text("Open after dark").font(.headline)
            }
            .foregroundStyle(.white)
        }
        .onAppear { mark("appear") }
    }
}
