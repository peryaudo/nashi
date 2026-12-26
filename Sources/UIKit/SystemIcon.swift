// SPDX-License-Identifier: Apache-2.0

import Foundation
import CoreGraphics
internal import ObjectiveC

/// The icon that stands for one of Apple's symbol names (PROMPT.md §2.2 item 10): the set's outline,
/// changed only in size, color and mirroring. For UIKit and SwiftUI alone.
package enum SystemIcon {
    private static let largestPixelSide: CGFloat = 4096

    /// The outline with the set's square view box laid on `rect`, whose y points downward.
    /// Nil for a name the table lacks, a NaN weight, or a rectangle that is empty or not finite.
    package static func path(named name: String, weight: UIFont.Weight, in rect: CGRect, mirrored: Bool = false) -> CGPath? {
        guard let entry = SystemIconTable.icon(for: name), !weight.rawValue.isNaN,
              rect.origin.x.isFinite, rect.origin.y.isFinite, rect.width.isFinite, rect.height.isFinite,
              rect.width > 0, rect.height > 0 else { return nil }
        let outline = read(SystemIconTable.fileName(entry.icon, filled: entry.filled, weight: setWeight(weight)))
        let flipped = mirrored != SystemIconTable.mirrored.contains(name)
        func place(_ point: SystemIconOutline.Point) -> CGPoint {
            let x = CGFloat((point.x - outline.minX) / outline.width)
            let y = CGFloat((point.y - outline.minY) / outline.height)
            return CGPoint(x: rect.minX + (flipped ? 1 - x : x) * rect.width, y: rect.minY + y * rect.height)
        }
        let path = CGMutablePath()
        for segment in outline.segments {
            switch segment {
            case .move(let point): path.move(to: place(point))
            case .line(let point): path.addLine(to: place(point))
            case .quad(let control, let end): path.addQuadCurve(to: place(end), control: place(control))
            case .close: path.closeSubpath()
            }
        }
        return path
    }

    /// A square image of `size` points in `color`. Nil where `path` is nil, or when the image would
    /// have no pixel or more than 4096 to a side.
    @MainActor
    package static func image(named name: String, weight: UIFont.Weight, size: CGFloat, color: UIColor,
                             scale: CGFloat? = nil, mirrored: Bool = false) -> UIImage? {
        let scale = scale ?? UIScreen.main.scale
        let pixels = (size * scale).rounded(.up)
        guard size > 0, scale > 0, pixels.isFinite, pixels >= 1, pixels <= largestPixelSide,
              let outline = path(named: name, weight: weight,
                                 in: CGRect(x: 0, y: 0, width: size * scale, height: size * scale), mirrored: mirrored),
              let context = CGContext(data: nil, width: Int(pixels), height: Int(pixels), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.translateBy(x: 0, y: pixels)
        context.scaleBy(x: 1, y: -1)
        context.addPath(outline)
        context.setFillColor(color.cgColor)
        context.fillPath()
        return context.makeImage().map { UIImage(cgImage: $0, scale: scale, orientation: .up) }
    }

    /// An image of `size` points that holds the icon in `color`, its outline scaled evenly to the largest
    /// extent that lies in `box` (points, y downward) and centered there; `placed`, a scale and a move,
    /// then takes it to where it lies in the image. Nil where `path` is nil, or when the image would have no
    /// pixel or more than 4096 to a side.
    package static func image(named name: String, weight: UIFont.Weight, size: CGSize, fitting box: CGRect,
                             color: CGColor, scale: CGFloat, mirrored: Bool = false,
                             placed: CGAffineTransform = .identity) -> UIImage? {
        let width = (size.width * scale).rounded(), height = (size.height * scale).rounded()
        guard scale > 0, width >= 1, height >= 1, width <= largestPixelSide, height <= largestPixelSide,
              box.width > 0, box.height > 0, box.width.isFinite, box.height.isFinite,
              box.origin.x.isFinite, box.origin.y.isFinite,
              let unit = path(named: name, weight: weight, in: CGRect(x: 0, y: 0, width: 1, height: 1), mirrored: mirrored)
        else { return nil }
        let ink = unit.boundingBoxOfPath
        let side = min(box.width / ink.width, box.height / ink.height)
        let view = CGRect(x: box.midX - side * ink.midX, y: box.midY - side * ink.midY, width: side, height: side)
        let shown = view.applying(placed)
        let pixels = CGRect(x: shown.minX * scale, y: shown.minY * scale, width: shown.width * scale,
                            height: shown.height * scale)
        guard let outline = path(named: name, weight: weight, in: pixels, mirrored: mirrored),
              let context = CGContext(data: nil, width: Int(width), height: Int(height), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.translateBy(x: 0, y: height)
        context.scaleBy(x: 1, y: -1)
        context.addPath(chords(of: outline))
        context.setFillColor(color)
        context.fillPath()
        return context.makeImage().map { UIImage(cgImage: $0, scale: scale, orientation: .up) }
    }

    /// The outline (in pixels) with each curve as chords within a tenth of a pixel. CoreGraphics rasterizes
    /// straight edges many times faster than curves, and nothing compares the icons' pixels (ADR-0299).
    private static func chords(of outline: CGPath) -> CGPath {
        let chords = CGMutablePath()
        outline.applyWithBlock { element in
            let points = element.pointee.points
            switch element.pointee.type {
            case .moveToPoint: chords.move(to: points[0])
            case .addLineToPoint: chords.addLine(to: points[0])
            case .addQuadCurveToPoint:
                let start = chords.currentPoint, control = points[0], end = points[1]
                // With n chords a curve strays at most |start - 2 control + end| / 4n² from them.
                let bend = hypot(start.x - 2 * control.x + end.x, start.y - 2 * control.y + end.y)
                let count = max(1, Int((bend / 0.4).squareRoot().rounded(.up)))
                for index in 1...count {
                    let t = CGFloat(index) / CGFloat(count), u = 1 - t
                    chords.addLine(to: CGPoint(x: u * u * start.x + 2 * u * t * control.x + t * t * end.x,
                                               y: u * u * start.y + 2 * u * t * control.y + t * t * end.y))
                }
            case .addCurveToPoint: fatalError("SystemIcon: an outline has no cubic curve")
            case .closeSubpath: chords.closeSubpath()
            @unknown default: fatalError("SystemIcon: an unknown path element")
            }
        }
        return chords
    }

    /// The set's weight for Apple's: for each of the nine named weights, the one whose icons cover a part
    /// of their boxes nearest to what the simulator's cover (ADR-0367).
    private static func setWeight(_ weight: UIFont.Weight) -> Int {
        let named: [(UIFont.Weight, Int)] = [(.ultraLight, 100), (.thin, 100), (.light, 200), (.regular, 300),
                                             (.medium, 300), (.semibold, 400), (.bold, 500), (.heavy, 600), (.black, 700)]
        return named.min { abs($0.0.rawValue - weight.rawValue) < abs($1.0.rawValue - weight.rawValue) }!.1
    }

    /// The bundle lies beside this library, where Sources/UIKit/build-module copies it.
    private static let bundle: SystemIconBundle = {
        guard let library = class_getImageName(UIImage.self) else {
            fatalError("SystemIcon: the path of the UIKit library is unavailable")
        }
        let path = (String(cString: library) as NSString).deletingLastPathComponent + "/" + SystemIconBundle.fileName
        do {
            return try SystemIconBundle(text: String(contentsOfFile: path, encoding: .utf8))
        } catch {
            fatalError("SystemIcon: cannot read the icons \(path): \(error)")
        }
    }()

    /// Each icon read once: the status bar asks for three with every picture of the screen.
    nonisolated(unsafe) private static var outlines: [String: SystemIconOutline] = [:]
    private static let outlinesLock = NSLock()

    private static func read(_ file: String) -> SystemIconOutline {
        outlinesLock.lock()
        defer { outlinesLock.unlock() }
        if let outline = outlines[file] { return outline }
        guard let text = bundle.files[file] else { fatalError("SystemIcon: the icons lack \(file)") }
        do {
            let outline = try SystemIconOutline(svg: String(text))
            outlines[file] = outline
            return outline
        } catch {
            fatalError("SystemIcon: cannot read the icon \(file): \(error)")
        }
    }
}
