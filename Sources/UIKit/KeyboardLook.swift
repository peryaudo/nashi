// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

// The software keyboard as the picture of the screen alone shows it (ADR-0301): a plain look of
// Nashi's own, with no window or view behind it.

/// Draws the keyboard over a picture of `window` while one is up, in a context whose coordinates
/// are the screen's and grow downwards.
@MainActor
internal func drawKeyboard(in context: CGContext, over window: UIWindow) {
    guard nashiKeyboardIsUp() else { return }
    let frame = nashiKeyboardFrame()
    let dark = window.effectiveUserInterfaceStyle == .dark
    func color(_ red: Int, _ green: Int, _ blue: Int) -> CGColor {
        CGColor(srgbRed: CGFloat(red) / 255, green: CGFloat(green) / 255, blue: CGFloat(blue) / 255, alpha: 1)
    }
    let ground = dark ? color(43, 43, 43) : color(209, 212, 217)
    let letterKey = dark ? color(107, 107, 107) : color(255, 255, 255)
    let otherKey = dark ? color(70, 70, 70) : color(171, 177, 186)
    let ink = dark ? color(255, 255, 255) : color(0, 0, 0)
    context.saveGState()
    defer { context.restoreGState() }
    context.clip(to: frame)
    context.setFillColor(ground)
    context.fill(frame)

    let margin: CGFloat = 3, gap: CGFloat = 6, height: CGFloat = 43, pitch: CGFloat = 54
    // Ten letter keys fill the width.
    let unit = (frame.width - 2 * margin - 9 * gap) / 10
    func key(_ row: Int, _ x: CGFloat, _ width: CGFloat, _ fill: CGColor) -> CGRect {
        let rect = CGRect(x: x, y: frame.minY + 10 + CGFloat(row) * pitch, width: width, height: height)
        context.addPath(CGPath(roundedRect: rect, cornerWidth: 5, cornerHeight: 5, transform: nil))
        context.setFillColor(fill)
        context.fillPath()
        context.setFillColor(ink)
        return rect
    }
    func write(_ text: String, size: CGFloat, on rect: CGRect) {
        drawChromeText(text, font: UIFont.systemFont(ofSize: size),
                       centre: rect.midX, baseline: rect.midY + size * 0.35, in: context)
    }
    /// The icon that stands for the symbol, or `word` where the table has none.
    func mark(_ symbol: String, _ word: String, on rect: CGRect) {
        let box = CGRect(x: rect.midX - 12, y: rect.midY - 12, width: 24, height: 24)
        if let path = SystemIcon.path(named: symbol, weight: .regular, in: box) {
            context.addPath(path)
            context.fillPath()
        } else {
            write(word, size: 14, on: rect)
        }
    }
    for (row, letters) in ["qwertyuiop", "asdfghjkl", "zxcvbnm"].enumerated() {
        let span = CGFloat(letters.count) * (unit + gap) - gap
        for (index, letter) in letters.enumerated() {
            let rect = key(row, frame.midX - span / 2 + CGFloat(index) * (unit + gap), unit, letterKey)
            write(String(letter), size: 22, on: rect)
        }
    }
    let side = unit * 1.3
    mark("shift", "shift", on: key(2, frame.minX + margin, side, otherKey))
    mark("delete.left", "delete", on: key(2, frame.maxX - margin - side, side, otherKey))
    let wide = unit * 2.5
    write("123", size: 16, on: key(3, frame.minX + margin, wide, otherKey))
    write("space", size: 16, on: key(3, frame.minX + margin + wide + gap,
                                     frame.width - 2 * (margin + wide + gap), letterKey))
    mark("return", "return", on: key(3, frame.maxX - margin - wide, wide, otherKey))
}
