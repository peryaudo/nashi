// SPDX-License-Identifier: Apache-2.0

import Glibc
import SwiftUI

private func mark(_ event: String) {
    let line = "Title fixture \(event)\n"
    _ = line.withCString { write(STDERR_FILENO, $0, strlen($0)) }
}

@main
struct CostByPartsFixture: App {
    var body: some Scene {
        WindowGroup { TitleScreen() }
    }
}

@MainActor
private enum FrameDiameter {
    private static var lastDate: Double?
    private static var repeats = 0

    static func at(_ date: Double) -> Double {
        repeats = lastDate == date ? repeats + 1 : 0
        lastDate = date
        return date.truncatingRemainder(dividingBy: 3600) / 360 + Double(repeats) / 10_000
    }
}

private struct TitleScreen: View {
    @State private var moving = false
    @State private var tapped = false

    var body: some View {
        let _ = mark("body")
        ZStack {
            Image("sky").resizable().ignoresSafeArea()
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { timeline in
                let seconds = timeline.date.timeIntervalSinceReferenceDate
                let _ = mark("timeline \(seconds)")
                Canvas { canvas, _ in
                    mark("canvas \(seconds)")
                    // A state pass can draw the same date as the preceding pass.
                    // Vary the diameter on those repeats as well.
                    let phase = seconds.truncatingRemainder(dividingBy: 3600)
                    let baseDiameter = 8 + FrameDiameter.at(seconds)
                    for index in 0..<52 {
                        let x = Double(index % 8) * 38 + 20 + 7 * sin(phase + Double(index))
                        let y = Double(index / 8) * 70 + 20 + 9 * cos(phase + Double(index))
                        let diameter = baseDiameter + Double(index) / 6
                        let oval = Path(ellipseIn: CGRect(x: x, y: y, width: diameter, height: diameter * 1.4))
                        canvas.fill(oval, with: .color(.white.opacity(0.24)))
                        if index.isMultiple(of: 2) {
                            canvas.stroke(oval, with: .color(.yellow), lineWidth: 2)
                        }
                    }
                }
            }
            Image("lantern").resizable().frame(width: 220, height: 280)
                .shadow(color: .black.opacity(0.6), radius: 8)
                .offset(x: moving ? 24 : -24, y: -60)
            Text(tapped ? "Next stop" : "Moon ferry")
                .font(.headline)
                .foregroundStyle(.white)
                .padding(12)
                .background(Color.blue, in: Capsule())
                .opacity(moving ? 0.55 : 1)
                .offset(y: 170)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            mark("tap")
            tapped.toggle()
        }
        .onAppear {
            mark("appear")
            withAnimation(.linear(duration: 1).repeatForever()) { moving = true }
        }
    }
}
