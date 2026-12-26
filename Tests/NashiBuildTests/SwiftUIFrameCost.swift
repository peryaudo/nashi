// SPDX-License-Identifier: Apache-2.0
// The screen test_frame_cost.py times and pictures, and one of each kind of canvas drawing.
import SwiftUI
import UIKit

@main
struct SampleApp: App {
    var body: some Scene {
        WindowGroup {
            // `still <seconds>` shows the screen at one time, `kinds` the filters, modes and gradients, `plain`
            // those of the normal mode, which the canvas may draw with the faster arithmetic, `stops` hard
            // color stops.
            let arguments = CommandLine.arguments
            if arguments.contains("kinds") {
                Kinds()
            } else if arguments.contains("plain") {
                Plain()
            } else if arguments.contains("stops") {
                Stops()
            } else if let still = arguments.firstIndex(of: "still"), let time = Double(arguments[still + 1]) {
                Screen(time: time)
            } else {
                Screen(time: nil)
            }
        }
    }
}

private let artwork: UIImage = {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    return UIGraphicsImageRenderer(size: CGSize(width: 800, height: 400), format: format).image { context in
        for index in 0..<80 {
            UIColor(hue: CGFloat(index % 16) / 16, saturation: 0.7, brightness: 0.9, alpha: 0.9).setFill()
            context.fill(CGRect(x: index % 10 * 80, y: index / 10 * 50, width: 70, height: 45))
        }
    }
}()

struct Circles: View {
    let time: Double

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(white: 0.95))
            for index in 0..<150 {
                let n = Double(index)
                let radius = 12 + Double(index % 5) * 7
                let x = size.width * (0.5 + 0.48 * sin(n * 2.4 + time * (0.3 + n.truncatingRemainder(dividingBy: 7) / 20)))
                let y = size.height * (0.5 + 0.48 * cos(n * 1.7 + time * 0.4))
                let circle = Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius))
                let color = Color(hue: n.truncatingRemainder(dividingBy: 12) / 12, saturation: 0.8, brightness: 0.9, opacity: 0.45)
                switch index % 6 {
                case 0, 3:
                    context.fill(circle, with: color.shading)
                case 1, 4:
                    context.fill(circle, with: .linearGradient(
                        Gradient(colors: [color, color.opacity(0.2)]), startPoint: CGPoint(x: x - radius, y: y - radius),
                        endPoint: CGPoint(x: x + radius, y: y + radius)))
                case 2:
                    var blurred = context
                    blurred.addFilter(.blur(radius: 6))
                    blurred.fill(circle, with: color.shading)
                default:
                    var shadowed = context
                    shadowed.addFilter(.shadow(color: .black.opacity(0.35), radius: 5, x: 3, y: 4))
                    shadowed.fill(circle, with: color.shading)
                }
            }
        }
        .ignoresSafeArea()
    }
}

extension Color {
    var shading: GraphicsContext.Shading { .color(self) }
}

struct Screen: View {
    let time: Double?
    @State private var up = false
    // Nothing moves before the button is tapped, so the session comes to rest after the launch.
    @State private var running = false

    var body: some View {
        ZStack {
            if let time {
                Circles(time: time)
            } else {
                TimelineView(.animation(paused: !running)) { Circles(time: $0.date.timeIntervalSinceReferenceDate) }
                    .ignoresSafeArea()
            }
            VStack {
                Image(uiImage: artwork).resizable().scaledToFit()
                    .offset(y: up ? -12 : 12)
                Spacer()
                Button {
                    running = true
                    withAnimation(.easeInOut(duration: 1).repeatForever()) { up = true }
                } label: {
                    Text("Continue").padding(.horizontal, 40).padding(.vertical, 14)
                        .background(Capsule().fill(.blue))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.4), radius: 8, y: 4)
                }
            }
        }
    }
}

private let modes: [GraphicsContext.BlendMode] = [
    .normal, .multiply, .screen, .overlay, .darken, .lighten, .colorDodge, .colorBurn, .softLight, .hardLight,
    .difference, .exclusion, .hue, .saturation, .color, .luminosity, .clear, .copy, .sourceIn, .sourceOut, .sourceAtop,
    .destinationOver, .destinationIn, .destinationOut, .destinationAtop, .xor, .plusDarker, .plusLighter,
]

struct Kinds: View {
    var body: some View {
        Canvas { context, _ in
            let two = Gradient(colors: [.red, .blue.opacity(0.4), .yellow])
            func square(_ x: Double, _ y: Double, _ side: Double) -> Path { Path(CGRect(x: x, y: y, width: side, height: side)) }
            func disc(_ x: Double, _ y: Double, _ side: Double) -> Path { Path(ellipseIn: CGRect(x: x, y: y, width: side, height: side)) }
            // Every mode, of an opaque and a translucent source, over an opaque and a translucent part.
            for (index, mode) in modes.enumerated() {
                let x = Double(index % 8) * 50 + 2, y = Double(index / 8) * 50 + 60
                context.fill(square(x, y, 30), with: .color(red: 0.8, green: 0.5, blue: 0.2))
                context.fill(square(x, y + 24, 20), with: .color(red: 0.1, green: 0.7, blue: 0.4, opacity: 0.5))
                var blended = context
                blended.blendMode = mode
                blended.fill(disc(x + 10, y + 8, 30), with: .color(red: 0.3, green: 0.4, blue: 0.9, opacity: index % 2 == 0 ? 0.6 : 1))
                blended.opacity = 0.7
                blended.fill(disc(x + 2, y + 22, 20), with: .linearGradient(two, startPoint: CGPoint(x: x, y: y), endPoint: CGPoint(x: x + 20, y: y + 40)))
            }
            // Gradients of every kind and option.
            let options: [GraphicsContext.GradientOptions] = [[], .repeat, .mirror, .linearColor]
            for (index, option) in options.enumerated() {
                let x = Double(index) * 100 + 2
                context.fill(square(x, 270, 45), with: .linearGradient(two, startPoint: CGPoint(x: x + 10, y: 270), endPoint: CGPoint(x: x + 30, y: 300), options: option))
                context.fill(disc(x + 48, 270, 45), with: .radialGradient(two, center: CGPoint(x: x + 70, y: 292), startRadius: 4, endRadius: 16, options: option))
                context.fill(disc(x + 24, 320, 45), with: .conicGradient(two, center: CGPoint(x: x + 46, y: 342), angle: .degrees(30), options: option))
            }
            context.fill(disc(20, 370, 50), with: .style(LinearGradient(colors: [.green, .purple], startPoint: .top, endPoint: .bottomTrailing)))
            context.fill(disc(80, 370, 50), with: .style(RadialGradient(colors: [.green, .purple], center: .center, startRadius: 2, endRadius: 24)))
            // Filters.
            var blurred = context
            blurred.addFilter(.blur(radius: 5))
            blurred.fill(disc(150, 375, 40), with: .color(.red.opacity(0.8)))
            blurred.fill(disc(-10, 375, 30), with: .color(.blue))
            var opaque = context
            opaque.addFilter(.blur(radius: 3, options: .opaque))
            opaque.fill(square(215, 375, 40), with: .color(.green.opacity(0.6)))
            let choices: [GraphicsContext.ShadowOptions] = [[], .shadowAbove, .shadowOnly, .invertsAlpha, .disablesGroup]
            for (index, option) in choices.enumerated() {
                var shadowed = context
                shadowed.clip(to: square(Double(index) * 75 + 10, 440, 70))
                shadowed.addFilter(.shadow(color: .black.opacity(0.7), radius: 4, x: 8, y: 6, options: option))
                shadowed.fill(disc(Double(index) * 75 + 22, 452, 40), with: .color(.orange.opacity(0.9)))
            }
            var far = context
            far.addFilter(.shadow(color: .purple, radius: 0, x: -30, y: 40))
            far.fill(square(380, 500, 40), with: .color(.yellow))
            var both = context
            both.addFilter(.shadow(color: .blue, radius: 3, x: 5, y: 5, blendMode: .multiply))
            both.addFilter(.blur(radius: 2))
            both.opacity = 0.8
            both.fill(disc(60, 525, 50), with: .linearGradient(two, startPoint: CGPoint(x: 60, y: 525), endPoint: CGPoint(x: 110, y: 575)))
            both.stroke(disc(60, 525, 50), with: .color(.black), lineWidth: 3)
            // Clips, layers, strokes, images and text.
            var clipped = context
            clipped.clip(to: disc(140, 520, 70))
            clipped.clip(to: square(150, 515, 60), options: .inverse)
            clipped.fill(square(130, 510, 100), with: .color(.pink))
            var masked = context
            masked.clipToLayer { layer in layer.fill(disc(230, 520, 60), with: .linearGradient(Gradient(colors: [.black, .clear]), startPoint: CGPoint(x: 230, y: 520), endPoint: CGPoint(x: 290, y: 580))) }
            masked.fill(square(220, 510, 90), with: .color(.teal))
            var layered = context
            layered.opacity = 0.5
            layered.blendMode = .multiply
            layered.drawLayer { layer in
                layer.fill(disc(300, 520, 50), with: .color(.red))
                layer.fill(disc(330, 530, 50), with: .color(.green.opacity(0.7)))
            }
            var group = context
            group.addFilter(.shadow(color: .black, radius: 2, x: 4, y: 4))
            group.drawLayer { layer in layer.fill(disc(20, 590, 40), with: .color(.mint)) }
            context.stroke(disc(80, 590, 40), with: .color(.indigo), style: StrokeStyle(lineWidth: 6, dash: [10, 4]))
            var turned = context
            turned.translateBy(x: 170, y: 600)
            turned.rotate(by: .degrees(33))
            turned.draw(Image(uiImage: artwork), in: CGRect(x: 0, y: 0, width: 80, height: 40))
            context.draw(Text("Canvas").font(.title).foregroundStyle(.brown), at: CGPoint(x: 260, y: 600), anchor: .topLeading)
            // Past the edges, on every side.
            context.fill(disc(-30, 640, 70), with: .color(.cyan.opacity(0.5)))
            context.fill(disc(370, 660, 70), with: .color(.cyan))
            context.fill(disc(180, 850, 70), with: .color(.cyan.opacity(0.5)))
            // A mode that widens what lies below, over the edge of a curve.
            for (index, mode) in [GraphicsContext.BlendMode.colorDodge, .colorBurn].enumerated() {
                let x = Double(index) * 80 + 20, level = index == 0 ? 0.97 : 0.03
                context.fill(disc(x, 700, 60), with: .color(red: 0.51, green: 0.42, blue: 0.33, opacity: 0.77))
                var widening = context
                widening.blendMode = mode
                widening.fill(square(x - 4, 696, 68), with: .color(red: level, green: level, blue: level))
            }
        }
        .ignoresSafeArea()
    }
}

/// Nothing here widens a difference, so every shape takes the faster coverage, gradients and blurs.
struct Plain: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(white: 0.95))
            let two = Gradient(colors: [.red, .blue.opacity(0.4)]), three = Gradient(colors: [.green, .clear, .purple])
            func disc(_ x: Double, _ y: Double, _ side: Double) -> Path { Path(ellipseIn: CGRect(x: x, y: y, width: side, height: side)) }
            // Curves of several shapes, cut by the edges too.
            for index in 0..<40 {
                let n = Double(index), x = n.truncatingRemainder(dividingBy: 8) * 52 - 12.3, y = (n / 8).rounded(.down) * 37 + 50.7
                let box = CGRect(x: x, y: y, width: 8 + n * 1.3, height: 40 - n * 0.9)
                let path = index % 3 == 0 ? RoundedRectangle(cornerRadius: 3 + n / 4).path(in: box)
                    : index % 3 == 1 ? Path(ellipseIn: box) : Capsule().path(in: box)
                context.fill(path, with: .color(Color(hue: n / 40, saturation: 0.9, brightness: 0.8, opacity: 0.3 + n / 60)))
            }
            // Every gradient kind and option, of two and of three colors.
            let options: [GraphicsContext.GradientOptions] = [[], .repeat, .mirror, .linearColor]
            for (index, option) in options.enumerated() {
                let x = Double(index) * 100 + 2
                for (row, colors) in [two, three].enumerated() {
                    let y = 260 + Double(row) * 150
                    context.fill(disc(x, y, 45), with: .linearGradient(colors, startPoint: CGPoint(x: x + 10, y: y), endPoint: CGPoint(x: x + 30, y: y + 30), options: option))
                    context.fill(disc(x + 48, y, 45), with: .radialGradient(colors, center: CGPoint(x: x + 70, y: y + 22), startRadius: 4, endRadius: 16, options: option))
                    context.fill(disc(x + 24, y + 50, 45), with: .conicGradient(colors, center: CGPoint(x: x + 46, y: y + 72), angle: .degrees(30), options: option))
                }
            }
            // Blurs and shadows of the normal mode, over one color and over many.
            var blurred = context
            blurred.addFilter(.blur(radius: 5))
            blurred.fill(disc(20, 560, 50), with: .color(.red.opacity(0.8)))
            blurred.fill(disc(80, 560, 50), with: .linearGradient(two, startPoint: CGPoint(x: 80, y: 560), endPoint: CGPoint(x: 130, y: 610)))
            blurred.fill(disc(-20, 600, 40), with: .color(.blue))
            let choices: [GraphicsContext.ShadowOptions] = [[], .shadowAbove, .shadowOnly, .invertsAlpha, .disablesGroup]
            for (index, option) in choices.enumerated() {
                var shadowed = context
                shadowed.addFilter(.shadow(color: .black.opacity(0.7), radius: 4, x: 8, y: 6, options: option))
                shadowed.fill(disc(Double(index) * 75 + 12, 640, 40), with: .color(.orange.opacity(0.9)))
                shadowed.fill(disc(Double(index) * 75 + 12, 690, 40), with: .radialGradient(three, center: CGPoint(x: Double(index) * 75 + 32, y: 710), startRadius: 0, endRadius: 20))
            }
            var both = context
            both.addFilter(.shadow(color: .blue, radius: 3, x: 5, y: 5))
            both.addFilter(.blur(radius: 2))
            both.opacity = 0.8
            both.stroke(disc(20, 750, 50), with: .color(.black), lineWidth: 3)
            var clipped = context
            clipped.clip(to: disc(100, 750, 70))
            clipped.fill(disc(130, 750, 70), with: .color(.pink))
            var layered = context
            layered.opacity = 0.5
            layered.drawLayer { layer in
                layer.fill(disc(200, 750, 50), with: .color(.red))
                layer.fill(disc(230, 760, 50), with: .color(.green.opacity(0.7)))
            }
            context.draw(Image(uiImage: artwork), in: CGRect(x: 290.4, y: 750.2, width: 90, height: 45))
            context.draw(Text("Canvas").font(.title).foregroundStyle(.brown), at: CGPoint(x: 160, y: 820), anchor: .topLeading)
        }
        .ignoresSafeArea()
    }
}

/// Linear gradients that turn from red to blue at their middle, which for these odd widths at three
/// pixels to a point is the center of a pixel. Positions stepped from pixel to pixel fall short of it.
struct Stops: View {
    var body: some View {
        Canvas { context, _ in
            let red = Color(red: 1, green: 0, blue: 0), blue = Color(red: 0, green: 0, blue: 1)
            let hard = Gradient(stops: [.init(color: red, location: 0), .init(color: red, location: 0.5),
                                        .init(color: blue, location: 0.5), .init(color: blue, location: 1)])
            let spans: [(left: Double, width: Double)] = [(0, 15), (0, 201), (1, 13), (2, 101), (1, 301)]
            for (index, span) in spans.enumerated() {
                let y = 100 + Double(index) * 30
                context.fill(Path(CGRect(x: span.left, y: y, width: span.width, height: 20)),
                             with: .linearGradient(hard, startPoint: CGPoint(x: span.left, y: y),
                                                   endPoint: CGPoint(x: span.left + span.width, y: y)))
            }
        }
        .ignoresSafeArea()
    }
}
