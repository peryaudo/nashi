// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// The window drawn at the scale of 3: its picture and its sRGB bytes.
@MainActor
private func drawn<V: View>(_ root: V) -> (picture: UIImage, bytes: [UInt8], width: Int, height: Int)? {
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.overrideUserInterfaceStyle = .light
    window.rootViewController = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = true
    format.preferredRange = .standard
    let picture = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let width = Int(window.bounds.width) * 3
    let height = Int(window.bounds.height) * 3
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    guard let image = picture.cgImage, let space = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
    let done = bytes.withUnsafeMutableBytes { buffer -> Bool in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        return true
    }
    return done ? (picture, bytes, width, height) : nil
}

// The box, in points from the area's origin, of the pixels of an area that the rule takes; empty for none.
private func inked(_ bytes: [UInt8], _ width: Int, _ height: Int, _ area: CGRect,
                   _ takes: (Int, Int, Int) -> Bool) -> [Double] {
    let left = max(Int(area.minX * 3), 0), top = max(Int(area.minY * 3), 0)
    let right = min(Int(area.maxX * 3), width), bottom = min(Int(area.maxY * 3), height)
    var minX = Int.max, minY = Int.max, maxX = -1, maxY = -1
    var y = top
    while y < bottom {
        var x = left
        while x < right {
            let offset = (y * width + x) * 4
            if takes(Int(bytes[offset]), Int(bytes[offset + 1]), Int(bytes[offset + 2])) {
                minX = min(minX, x)
                maxX = max(maxX, x)
                minY = min(minY, y)
                maxY = max(maxY, y)
            }
            x += 1
        }
        y += 1
    }
    guard maxX >= 0 else { return [] }
    return [Double(minX - left) / 3, Double(minY - top) / 3,
            Double(maxX - minX + 1) / 3, Double(maxY - minY + 1) / 3]
}

@MainActor
private func keep(_ r: Recorder, _ picture: UIImage) {
    #if !NASHI_TARGET_PROBE_HOST
    let view = UIImageView(image: picture)
    view.frame = CGRect(origin: .zero, size: picture.size)
    r.screenshot("picture", view)
    #endif
}

private func origin(_ index: Int) -> CGPoint {
    CGPoint(x: 6 + CGFloat(index % 3) * 130, y: 100 + CGFloat(index / 3) * 100)
}

private struct Cells<Content: View>: View {
    let count: Int
    let content: (Int) -> Content
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white
            ForEach(0..<count, id: \.self) { index in
                content(index)
                    .foregroundStyle(Color.black)
                    .frame(width: 130, height: 100)
                    .offset(x: origin(index).x, y: origin(index).y)
            }
        }
        .ignoresSafeArea()
    }
}

// Records under each key the box of colored pixels inside the key's cell of 130 by 100 points.
@MainActor
private func boxes<V: View>(_ r: Recorder, _ keys: [String], _ content: @escaping (Int) -> V) {
    guard let found = drawn(Cells(count: keys.count, content: content)) else {
        r.record("drawn", false)
        return
    }
    keep(r, found.picture)
    for (index, key) in keys.enumerated() {
        let area = CGRect(origin: origin(index), size: CGSize(width: 130, height: 100))
        let box = inked(found.bytes, found.width, found.height, area) { $0 + $1 + $2 < 753 }
        r.record(key + "Colored", !box.isEmpty)
        if !box.isEmpty { r.record(key + "Box", box, as: .geometry) }
    }
}

@MainActor
func probe_SwiftUI_SymbolImages_drawn_box_resizable_frames(_ r: Recorder) {
    let names = ["heart.fill", "bell.badge", "square"]
    let sizes = [CGSize(width: 80, height: 80), CGSize(width: 120, height: 60)]
    let keys = names.flatMap { name in sizes.map { "\(name)_\(Int($0.width))x\(Int($0.height))" } }
    boxes(r, keys) { index in
        Image(systemName: names[index / 2])
            .resizable()
            .frame(width: sizes[index % 2].width, height: sizes[index % 2].height)
    }
}
