// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import UIKit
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
    @State private var showingMap = false

    var body: some View {
        let _ = mark("body")
        let moving = CommandLine.arguments.contains("--moving-title")
        ZStack {
            Color.black.ignoresSafeArea()
            if moving {
                ZStack {
                    MovingLights().frame(width: 390, height: 700)
                    if CommandLine.arguments.contains("--scale-mark") {
                        ScalingMark().offset(x: 180).allowsHitTesting(false).accessibilityHidden(true)
                    }
                    if CommandLine.arguments.contains("--changing-color") {
                        ChangingColor().offset(x: 180).allowsHitTesting(false).accessibilityHidden(true)
                    }
                    if CommandLine.arguments.contains("--blinking-title") {
                        BlinkingLight().allowsHitTesting(false).accessibilityHidden(true)
                    }
                }
                .id(showingMap)
                .contentShape(Rectangle())
                .onTapGesture {
                    mark("tap")
                    showingMap.toggle()
                }
            }
            VStack(spacing: 16) {
                Text(showingMap ? "Night Market Map" : "Night Market").font(.largeTitle)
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


private struct BlinkingLight: View {
    @State private var lit = false

    var body: some View {
        Color.white.frame(width: 6, height: 6)
            .opacity(lit ? 1 : 0.2)
            .onAppear {
                withAnimation(.linear(duration: 0.8).repeatForever()) { lit = true }
            }
    }
}

private struct ScalingMark: View {
    @State private var expanded = false

    var body: some View {
        Color.white.frame(width: 6, height: 4)
            .scaleEffect(expanded ? 1.5 : 1)
            .onAppear {
                withAnimation(.linear(duration: 0.8).repeatForever()) { expanded = true }
            }
    }
}

private struct ChangingColor: View {
    @State private var changed = false

    var body: some View {
        (changed ? Color.red : Color.blue)
            .frame(width: 6, height: 6)
            .onAppear {
                withAnimation(.linear(duration: 0.8).repeatForever()) { changed = true }
            }
    }
}

@MainActor private enum TrialImages {
    static let first = tile(.white)
    static let second = tile(.orange)

    private static func tile(_ color: UIColor) -> Image {
        let size = CGSize(width: 8, height: 8)
        return Image(uiImage: UIGraphicsImageRenderer(size: size).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        })
    }
}

private struct MovingLights: View {
    var body: some View {
        let scaling = CommandLine.arguments.contains("--scale-mark")
        let coincident = CommandLine.arguments.contains("--coincident-timeline")
        let interval = coincident ? 1.0 / 120 : scaling ? 1.0 / 40 : 1.0 / 30
        return TimelineView(.animation(minimumInterval: interval)) { timeline in
            Canvas { canvas, size in
                mark("canvas")
                let time = timeline.date.timeIntervalSinceReferenceDate
                if coincident { mark("timeline \(time)") }
                if CommandLine.arguments.contains("--repeat-strokes") {
                    var line = Path()
                    line.move(to: CGPoint(x: 20, y: 20))
                    line.addLine(to: CGPoint(x: 80, y: 40))
                    canvas.stroke(line, with: .color(.white), lineWidth: 2)
                    canvas.stroke(line, with: .color(.white), lineWidth: 2)
                    canvas.stroke(line, with: .color(.white), lineWidth: 4)
                }
                if CommandLine.arguments.contains("--repeat-text") {
                    let rect = CGRect(x: 20, y: 20, width: 100, height: 30)
                    canvas.draw(Text("Market"), in: rect)
                    canvas.draw(Text("Market"), in: rect)
                    canvas.draw(Text("Square"), in: rect)
                }
                if CommandLine.arguments.contains("--repeat-images") {
                    let rect = CGRect(x: 20, y: 20, width: 8, height: 8)
                    canvas.draw(TrialImages.first, in: rect)
                    canvas.draw(TrialImages.first, in: rect)
                    canvas.draw(TrialImages.second, in: rect)
                }
                if CommandLine.arguments.contains("--repeat-grid") {
                    for index in 0..<65 {
                        let x = CGFloat(index * 4 + 20)
                        var line = Path()
                        line.move(to: CGPoint(x: x, y: 20))
                        line.addLine(to: CGPoint(x: x + 5, y: 30))
                        canvas.stroke(line, with: .color(.white))
                    }
                    for index in 0..<33 {
                        canvas.draw(Text("Market \(index)"), in: CGRect(x: 20, y: 40, width: 100, height: 30))
                    }
                    for index in 0..<17 {
                        canvas.draw(TrialImages.first, in: CGRect(x: 20 + index * 8, y: 80, width: 8, height: 8))
                    }
                }
                let band = Path(CGRect(origin: .zero, size: size))
                let colors = [Color.clear, .purple.opacity(0.24), .blue.opacity(0.18), .clear]
                let end = CGPoint(x: size.width * (0.5 + 0.2 * sin(time)), y: size.height)
                canvas.fill(band, with: .linearGradient(Gradient(colors: colors), startPoint: .zero, endPoint: end))
                guard !scaling else { return }
                for index in 0..<768 {
                    let phase = time * 0.4 + Double(index)
                    let x = CGFloat(index * 37 % 769) * size.width / 768 + 4 * sin(phase)
                    let y = size.height * (0.5 + 0.48 * cos(phase))
                    let center = CGPoint(x: x, y: y)
                    let radius = CGFloat(4 + index % 7)
                    let colors = [Color.blue.opacity(0.28), .clear]
                    canvas.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)),
                                with: .radialGradient(Gradient(colors: colors), center: center,
                                                      startRadius: 0, endRadius: radius))
                }
                for index in 0..<96 {
                    let phase = time + Double(index)
                    let x = CGFloat(index) * size.width / 96 + 8 * sin(phase)
                    let y = size.height * (0.5 + 0.4 * cos(phase))
                    let center = CGPoint(x: x, y: y)
                    let radius: CGFloat = 46
                    let colors: [Color] = [index.isMultiple(of: 2) ? .yellow.opacity(0.65) : .orange.opacity(0.65),
                                           .clear]
                    canvas.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)),
                                with: .radialGradient(Gradient(colors: colors), center: center,
                                                      startRadius: 0, endRadius: radius))
                }
            }
        }
    }
}
