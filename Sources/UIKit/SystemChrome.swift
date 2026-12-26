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
    fileprivate static var font: UIFont { UIFont.systemFont(ofSize: 17, weight: .semibold) }

    /// Hours and minutes as the locale writes them, without the day period. Where the system font
    /// lacks a character of that, such as the locale's own digits, the same hours in Latin digits.
    package static var text: String {
        let locale = locale()
        guard let template = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: locale) else {
            fatalError("StatusBarClock: no time pattern for the locale \(locale.identifier)")
        }
        var pattern = "", hours = ""
        var quoted = false
        for character in template {
            if character == "'" { quoted.toggle() }
            if quoted || !"abB".contains(character) { pattern.append(character) }
            if !quoted, "hHkK".contains(character) { hours.append(character) }
        }
        func format(_ pattern: String, _ locale: Locale) -> String {
            let formatter = DateFormatter()
            formatter.locale = locale
            formatter.timeZone = timeZone()
            formatter.dateFormat = pattern
            return formatter.string(from: now())
        }
        let own = format(pattern.trimmingCharacters(in: .whitespaces), locale)
        return font.runs(own) != nil ? own : format(hours + ":mm", Locale(identifier: "en_US_POSIX"))
    }
}

/// The gray levels of the time and of the marks in the last picture of the screen.
@MainActor private var statusBarInk: (clock: CGFloat, marks: CGFloat)?

/// The gray level of the status bar's ink over `rect`: white on a dark ground and black on a light
/// one, by the mean luma of the picture's pixels there; between the two, and where the picture of a
/// smaller key window holds none of `rect`, the `last` one stays
/// (docs/spec/NashiHost/SessionRequests.md).
@MainActor
private func statusInk(over rect: CGRect, in context: CGContext, after last: CGFloat) -> CGFloat {
    guard let data = context.data else { fatalError("statusInk: the picture has no pixels to read") }
    let pixels = rect.applying(context.userSpaceToDeviceSpaceTransform).integral
        .intersection(CGRect(x: 0, y: 0, width: context.width, height: context.height))
    guard !pixels.isEmpty else { return last }
    // Premultiplied RGBA, so a clear pixel counts as the black behind the screen.
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    var sum = 0
    for row in Int(pixels.minY)..<Int(pixels.maxY) {
        for column in Int(pixels.minX)..<Int(pixels.maxX) {
            let offset = row * context.bytesPerRow + column * 4
            // Rec. 709 weights of the encoded values, in ten thousandths.
            sum += 2126 * Int(bytes[offset]) + 7152 * Int(bytes[offset + 1]) + 722 * Int(bytes[offset + 2])
        }
    }
    let luma = Double(sum) / Double(pixels.width * pixels.height) / (10_000 * 255)
    return luma < 0.4 ? 1 : luma > 0.7 ? 0 : last
}

private func gray(_ level: CGFloat) -> CGColor { CGColor(srgbRed: level, green: level, blue: level, alpha: 1) }

/// Draws over a picture of `window`, in a context whose coordinates are the screen's and grow downwards.
@MainActor
internal func drawSystemChrome(in context: CGContext, over window: UIWindow) {
    let screen = window.screen.bounds
    context.saveGState()
    defer { context.restoreGState() }
    func capsule(_ rect: CGRect, _ fill: CGColor) {
        let radius = min(rect.width, rect.height) / 2
        context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.setFillColor(fill)
        context.fillPath()
    }
    capsule(deviceCutout(in: screen), CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
    let parts = systemParts(over: window)
    let appearanceInk: CGFloat = window.effectiveUserInterfaceStyle == .dark ? 1 : 0
    if parts.homeIndicator {
        capsule(CGRect(x: screen.midX - 70, y: screen.maxY - 13, width: 140, height: 5),
                gray(appearanceInk))
    }
    guard parts.statusBar else { return }

    // Under a navigation bar the ink is the appearance's. Elsewhere the clock and the marks each
    // take theirs from what lies under them.
    var ink = (clock: appearanceInk, marks: appearanceInk)
    if (InterfaceGeometry.decidingController(of: window) as? UINavigationController)?.isNavigationBarHidden != false {
        let last = statusBarInk ?? ink
        ink.clock = statusInk(over: CGRect(x: screen.minX + 43, y: 23, width: 64, height: 20), in: context, after: last.clock)
        ink.marks = statusInk(over: CGRect(x: screen.maxX - 114, y: 23, width: 74, height: 20), in: context, after: last.marks)
    }
    statusBarInk = ink

    context.setFillColor(gray(ink.marks))
    for (name, centre) in [("cellularbars", 104.0), ("wifi", 78.0), ("battery.100percent", 50.0)] {
        let box = CGRect(x: screen.maxX - centre - 10, y: 23, width: 20, height: 20)
        guard let mark = SystemIcon.path(named: name, weight: .regular, in: box) else {
            fatalError("drawSystemChrome: no icon stands for \(name)")
        }
        context.addPath(mark)
        context.fillPath()
    }

    // Centred in the strip left of the pill, on the baseline the simulator's pictures show.
    context.setFillColor(gray(ink.clock))
    drawChromeText(StatusBarClock.text, font: StatusBarClock.font, centre: screen.minX + 74, baseline: 39, in: context)
}

/// One line of the system's own text in the fill color, its middle at `centre`.
@MainActor
internal func drawChromeText(_ line: String, font: UIFont, centre: CGFloat, baseline: CGFloat, in context: CGContext) {
    guard let runs = font.runs(line) else { fatalError("drawChromeText: the system font cannot draw \(line)") }
    let measured = runs.map { run in
        let ratio = font.pointSize / CGFloat(run.face.units)
        return (run: run, ratio: ratio,
                width: run.face.measure(run.text, member: "drawChromeText").0 * ratio)
    }
    context.saveGState()
    defer { context.restoreGState() }
    context.translateBy(x: centre - measured.reduce(0) { $0 + $1.width } / 2, y: baseline)
    context.scaleBy(x: 1, y: -1)
    for part in measured {
        context.saveGState()
        context.scaleBy(x: part.ratio, y: part.ratio)
        nashiFillGlyphOutlines(context, part.run.face.outlines(part.run.text))
        context.restoreGState()
        context.translateBy(x: part.width, y: 0)
    }
}
