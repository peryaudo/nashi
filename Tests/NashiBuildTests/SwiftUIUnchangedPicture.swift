// SPDX-License-Identifier: Apache-2.0
// The screen test_unchanged_picture.py times, counts and pictures: a scrolled list of decorated rows over
// a tiled image and a scalloped shape (docs/spec/SwiftUI/PictureCost.md).
import SwiftUI
import UIKit

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            // `changed <n>...` shows the screen as it is after the named changes, for a picture that nothing
            // was kept for.
            Screen(changes: Set(CommandLine.arguments.compactMap { Int($0) }))
        }
    }
}

private func tile(_ hue: CGFloat) -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { context in
        for index in 0..<4 {
            UIColor(hue: hue + CGFloat(index) / 24, saturation: 0.35, brightness: 0.95, alpha: 1).setFill()
            context.fill(CGRect(x: index % 2 * 20, y: index / 2 * 20, width: 20, height: 20))
        }
    }
}

private let tiles = [tile(0.55), tile(0.1)]

struct Scallops: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 20))
        // Nine arches, each of straight pieces: `Path` has no curve to add yet.
        for index in (0..<144).reversed() {
            let phase = Double(index % 16) / 16
            path.addLine(to: CGPoint(x: rect.minX + rect.width * CGFloat(index) / 144,
                                     y: rect.maxY - 20 + 20 * sin(phase * .pi)))
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        return path
    }
}

struct Row: View {
    let index: Int
    let changes: Set<Int>

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color(hue: Double(index) / 12, saturation: 0.6, brightness: 0.85))
                Text(String(UnicodeScalar(UInt8(65 + index)))).font(.headline).foregroundStyle(.white)
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading) {
                Text("Row number \(index)").font(.headline)
                Text("A second line of smaller text").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(12)
        .frame(height: changes.contains(3) && index == 2 ? 92 : 76)
        .background(RoundedRectangle(cornerRadius: 18)
            .fill((changes.contains(1) && index == 2 ? Color.yellow : Color(uiColor: .systemBackground)).opacity(0.65)))
        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(Color.indigo.opacity(0.5), lineWidth: 1.5))
        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
        .scaleEffect(changes.contains(5) && index == 2 ? 0.9 : 1)
    }
}

struct Screen: View {
    @State var changes: Set<Int>

    var body: some View {
        ZStack(alignment: .top) {
            Image(uiImage: tiles[changes.contains(2) ? 1 : 0]).resizable(resizingMode: .tile).ignoresSafeArea()
            Scallops().fill(Color.teal.opacity(0.45)).frame(height: 180).ignoresSafeArea()
            ScrollViewReader { proxy in
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(0..<12) { index in Row(index: index, changes: changes).id(index) }
                        }
                        .padding(.horizontal, 16)
                    }
                    // Six buttons of 60 by 40 points, whose centers the test taps: 51 + 60 n across, 820 down.
                    HStack(spacing: 0) {
                        ForEach(1..<6) { change in
                            Button {
                                if changes.contains(change) { changes.remove(change) } else { changes.insert(change) }
                            } label: {
                                Text("\(change)").frame(width: 60, height: 40)
                            }
                        }
                        Button { proxy.scrollTo(1, anchor: .top) } label: { Text("Scroll").frame(width: 60, height: 40) }
                    }
                    .frame(height: 40)
                }
            }
        }
        .preferredColorScheme(changes.contains(4) ? .dark : .light)
    }
}
