// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

// Painted columns and rows of one, three and six secure characters at 51 points.

// Premultiplied sRGB pixels of a view's drawing at three pixels to a point.
private struct Picture {
    var width = 0
    var height = 0
    var bytes: [UInt8] = []

    @MainActor
    init?(_ view: UIView, hierarchy: Bool) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { output in
            if hierarchy {
                _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
            } else {
                view.layer.render(in: output.cgContext)
            }
        }
        guard let drawn = image.cgImage,
              let context = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8,
                                      bytesPerRow: drawn.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else {
            return nil
        }
        context.setBlendMode(.copy)
        context.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
        width = drawn.width
        height = drawn.height
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: drawn.width * drawn.height * 4))
        withExtendedLifetime(context) {}
    }

    // Column and row are counted in pixels from the top left.
    func color(_ column: Int, _ row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [0, 0, 0, 0] }
        let offset = (row * width + column) * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
}

// The stretches of pixel columns, or rows, that hold a painted pixel, in points.
private func runs(_ flags: [Bool], from first: Int) -> [[Double]] {
    var found: [[Double]] = []
    var start: Int?
    for index in 0...flags.count {
        let painted = index < flags.count && flags[index]
        if painted, start == nil { start = index }
        if !painted, let begun = start {
            found.append([Double(first + begun) / 3, Double(first + index) / 3])
            start = nil
        }
    }
    return found
}

private func recordPainted(_ r: Recorder, _ key: String, _ picture: Picture, columns: Range<Int>, rows: Range<Int>,
                           _ painted: ([Double]) -> Bool) {
    let x = runs(columns.map { column in rows.contains { painted(picture.color(column, $0)) } }, from: columns.lowerBound)
    let y = runs(rows.map { row in columns.contains { painted(picture.color($0, row)) } }, from: rows.lowerBound)
    r.record(key + ".columnRuns", x.count)
    r.record(key + ".rowRuns", y.count)
    if !x.isEmpty { r.record(key + ".columns", x, as: .geometry) }
    if !y.isEmpty { r.record(key + ".rows", y, as: .geometry) }
}

@MainActor
func probe_UIKit_TextInput_look_secure_dots_51(_ r: Recorder) {
    for text in ["a", "abc", "abcdef"] {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 300, height: 80))
        field.borderStyle = .none
        field.font = .systemFont(ofSize: 51)
        field.textColor = UIColor(red: 0.8, green: 0, blue: 0, alpha: 1)
        field.isSecureTextEntry = true
        field.text = text
        let controller = UIViewController()
        controller.view.addSubview(field)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 80))
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = controller
        window.isHidden = false
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        for (way, hierarchy) in [("layer", false), ("hierarchy", true)] {
            let key = "\(way).\(text.count)"
            guard let picture = Picture(field, hierarchy: hierarchy) else {
                r.record(key + ".pixelsAvailable", false)
                continue
            }
            recordPainted(r, key, picture, columns: 0..<picture.width, rows: 0..<picture.height) { $0[3] > 0.5 }
            // The most opaque pixel shows the color the dots are painted in.
            var strongest = [0.0, 0.0, 0.0, 0.0]
            for row in 0..<picture.height {
                for column in 0..<picture.width where picture.color(column, row)[3] > strongest[3] {
                    strongest = picture.color(column, row)
                }
            }
            r.record(key + ".color", [strongest], as: .sample)
        }
    }
}
