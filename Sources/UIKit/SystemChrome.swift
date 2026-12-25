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

/// The gray level of the system's ink, black or white, whichever contrasts more with the mean
/// luminance of what the picture holds in `rect` (docs/spec/NashiHost/SessionRequests.md).
@MainActor
private func systemInk(over rect: CGRect, in context: CGContext) -> CGFloat {
    guard let data = context.data else { fatalError("systemInk: the picture has no pixels to read") }
    let pixels = rect.applying(context.userSpaceToDeviceSpaceTransform).integral
        .intersection(CGRect(x: 0, y: 0, width: context.width, height: context.height))
    guard !pixels.isEmpty else { fatalError("systemInk: \(rect) lies outside the picture") }
    // Relative luminance, https://www.w3.org/TR/WCAG21/#dfn-relative-luminance
    func linear(_ byte: UInt8) -> Double {
        let value = Double(byte) / 255
        return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }
    // Premultiplied RGBA, so a clear pixel counts as the black behind the screen.
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    var sum = 0.0
    for row in Int(pixels.minY)..<Int(pixels.maxY) {
        for column in Int(pixels.minX)..<Int(pixels.maxX) {
            let offset = row * context.bytesPerRow + column * 4
            sum += 0.2126 * linear(bytes[offset]) + 0.7152 * linear(bytes[offset + 1]) + 0.0722 * linear(bytes[offset + 2])
        }
    }
    let luminance = sum / Double(pixels.width * pixels.height)
    // Black's contrast (L + 0.05) / 0.05 against white's 1.05 / (L + 0.05).
    return (luminance + 0.05) * (luminance + 0.05) >= 1.05 * 0.05 ? 0 : 1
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
    if parts.homeIndicator {
        capsule(CGRect(x: screen.midX - 70, y: screen.maxY - 13, width: 140, height: 5),
                gray(window.effectiveUserInterfaceStyle == .dark ? 1 : 0))
    }
    guard parts.statusBar else { return }

    // The clock and the marks each take their ink from what lies under them.
    let clockInk = systemInk(over: CGRect(x: screen.minX + 43, y: 23, width: 64, height: 20), in: context)
    let marksInk = systemInk(over: CGRect(x: screen.maxX - 114, y: 23, width: 74, height: 20), in: context)

    context.setFillColor(gray(marksInk))
    for (name, centre) in [("cellularbars", 104.0), ("wifi", 78.0), ("battery.100percent", 50.0)] {
        let box = CGRect(x: screen.maxX - centre - 10, y: 23, width: 20, height: 20)
        guard let mark = SystemIcon.path(named: name, weight: .regular, in: box) else {
            fatalError("drawSystemChrome: no icon stands for \(name)")
        }
        context.addPath(mark)
        context.fillPath()
    }

    // Centred in the strip left of the pill, on the baseline the simulator's pictures show.
    context.setFillColor(gray(clockInk))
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
