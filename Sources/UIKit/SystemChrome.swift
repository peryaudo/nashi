// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

// What the system draws at the edges of the screen, on the picture of the screen alone (ADR-0301).
// The pill lies where the simulator's pictures of the pinned device show it; the other places
// follow those pictures by eye, and the home indicator, which they lack, is Nashi's own.

/// The time the status bar shows. A test sets `now`, `locale` and `timeZone`.
@MainActor
package enum StatusBarClock {
    package static var now: () -> Date = { Date() }
    package static var locale: () -> Locale = { Locale.current }
    package static var timeZone: () -> TimeZone = { TimeZone.current }

    /// Hours and minutes as the locale writes them, without the day period.
    package static var text: String {
        let locale = locale()
        guard let template = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: locale) else {
            fatalError("StatusBarClock: no time pattern for the locale \(locale.identifier)")
        }
        var pattern = ""
        var quoted = false
        for character in template {
            if character == "'" { quoted.toggle() }
            if quoted || !"abB".contains(character) { pattern.append(character) }
        }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone()
        formatter.dateFormat = pattern.trimmingCharacters(in: .whitespaces)
        return formatter.string(from: now())
    }
}

/// Draws over a picture of `window`, in a context whose coordinates are the screen's and grow downwards.
@MainActor
internal func drawSystemChrome(in context: CGContext, over window: UIWindow) {
    let screen = window.screen.bounds
    let ink: CGFloat = window.effectiveUserInterfaceStyle == .dark ? 1 : 0
    let color = CGColor(srgbRed: ink, green: ink, blue: ink, alpha: 1)
    context.saveGState()
    defer { context.restoreGState() }
    func capsule(_ rect: CGRect, _ fill: CGColor) {
        context.addPath(CGPath(roundedRect: rect, cornerWidth: rect.height / 2, cornerHeight: rect.height / 2,
                               transform: nil))
        context.setFillColor(fill)
        context.fillPath()
    }
    // 376 by 110 pixels, 42 below the top, in the simulator's pictures.
    capsule(CGRect(x: screen.midX - 376 / 6, y: 14, width: 376 / 3, height: 110 / 3),
            CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
    capsule(CGRect(x: screen.midX - 70, y: screen.maxY - 13, width: 140, height: 5), color)

    context.setFillColor(color)
    for (name, centre) in [("cellularbars", 104.0), ("wifi", 78.0), ("battery.100percent", 50.0)] {
        let box = CGRect(x: screen.maxX - centre - 10, y: 23, width: 20, height: 20)
        guard let mark = SystemIcon.path(named: name, weight: .regular, in: box) else {
            fatalError("drawSystemChrome: no icon stands for \(name)")
        }
        context.addPath(mark)
        context.fillPath()
    }

    let font = UIFont.systemFont(ofSize: 17, weight: .semibold)
    let line = StatusBarClock.text
    let runs = font.runs(line) ?? [(font.face, line)]
    let measured = runs.map { run in
        let ratio = font.pointSize / CGFloat(run.face.units)
        return (run: run, ratio: ratio,
                width: run.face.measure(run.text, member: "status bar time drawing").0 * ratio)
    }
    // Centred in the strip left of the pill, on the baseline the simulator's pictures show.
    context.translateBy(x: screen.minX + 74 - measured.reduce(0) { $0 + $1.width } / 2, y: 39)
    context.scaleBy(x: 1, y: -1)
    for part in measured {
        context.saveGState()
        context.scaleBy(x: part.ratio, y: part.ratio)
        nashiFillGlyphOutlines(context, part.run.face.outlines(part.run.text))
        context.restoreGState()
        context.translateBy(x: part.width, y: 0)
    }
}
