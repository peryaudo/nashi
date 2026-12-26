// SPDX-License-Identifier: Apache-2.0

// The screen of test_canvas_when_seen.py: motion that never ends over a full-screen canvas. Without
// arguments it runs. `-date <seconds>` draws that moment without motion. With `-slow <milliseconds>`
// the renderer takes that long from the first tap on; it prints the date it is given, and each tap is
// printed too.

import SwiftUI
import UIKit
#if canImport(Glibc)
import Glibc
#endif

private func circles(_ context: inout GraphicsContext, _ size: CGSize, _ time: Double) {
    for index in 0..<150 {
        let phase = Double(index) * 0.37
        let center = CGPoint(x: size.width * (0.5 + 0.45 * sin(time * 0.7 + phase * 3)),
                             y: size.height * (0.5 + 0.45 * cos(time * 0.5 + phase * 5)))
        let radius = 8 + Double(index % 7) * 4
        let path = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius))
        let color = Color(.sRGB, red: Double(index % 5) / 4, green: Double(index % 3) / 2, blue: 0.7, opacity: 0.5)
        switch index % 3 {
        case 0:
            context.fill(path, with: .color(color))
        case 1:
            context.fill(path, with: .linearGradient(Gradient(colors: [color, .yellow.opacity(0.4)]),
                                                     startPoint: CGPoint(x: center.x, y: center.y - radius),
                                                     endPoint: CGPoint(x: center.x, y: center.y + radius)))
        default:
            var layer = context
            layer.addFilter(index % 2 == 0 ? .blur(radius: 3) : .shadow(color: .black.opacity(0.4), radius: 3, x: 2, y: 2))
            layer.fill(path, with: .color(color))
        }
    }
}

private struct Backdrop: View {
    let fixed: Double?
    let delay: Int
    var body: some View {
        if let fixed {
            Canvas { context, size in circles(&context, size, fixed) }
        } else {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    if delay > 0 {
                        usleep(useconds_t(delay * 1000))
                        print("pass \(timeline.date.timeIntervalSinceReferenceDate)")
                        fflush(nil)
                    }
                    circles(&context, size, timeline.date.timeIntervalSinceReferenceDate)
                }
            }
        }
    }
}

private let picture: UIImage = UIGraphicsImageRenderer(size: CGSize(width: 402, height: 100)).image { context in
    for column in 0..<20 {
        UIColor(red: CGFloat(column) / 20, green: 0.5, blue: 1 - CGFloat(column) / 20, alpha: 0.8).setFill()
        context.fill(CGRect(x: CGFloat(column) * 402 / 20, y: 0, width: 402 / 20, height: 100))
    }
}

private struct Screen: View {
    let fixed: Double?
    let delay: Int
    @State private var bobbed = false
    @State private var taps = 0
    var body: some View {
        ZStack {
            Backdrop(fixed: fixed, delay: taps > 0 ? delay : 0).ignoresSafeArea()
            VStack {
                Image(uiImage: picture)
                    .resizable()
                    .frame(height: 100)
                    .offset(y: fixed.map { sin($0) * 10 } ?? (bobbed ? 10 : -10))
                    .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: bobbed)
                Spacer()
                Button {
                    taps += 1
                    if delay > 0 {
                        print("tapped")
                        fflush(nil)
                    }
                } label: {
                    Text("Taps \(taps)")
                        .accessibilityLabel("Taps \(taps)")
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 14)
                        .background(Capsule().fill(.blue))
                        .shadow(radius: 6)
                }
            }
            .padding(.vertical, 40)
        }
        .onAppear { if fixed == nil { bobbed = true } }
    }
}

@main
struct CanvasScreenApp: App {
    private let fixed: Double?
    private let delay: Int
    init() {
        let arguments = CommandLine.arguments
        func value(_ name: String) -> String? {
            arguments.firstIndex(of: name).map { arguments[$0 + 1] }
        }
        fixed = value("-date").map { Double($0)! }
        delay = value("-slow").map { Int($0)! } ?? 0
    }
    var body: some Scene {
        WindowGroup { Screen(fixed: fixed, delay: delay) }
    }
}
