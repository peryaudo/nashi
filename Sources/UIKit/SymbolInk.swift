// SPDX-License-Identifier: Apache-2.0

// Where a symbol's icon is drawn inside its image: docs/spec/UIKit/SymbolLookup.md, "The drawn box".
import Foundation
import CoreGraphics

enum SymbolInk {
    private static let recordedPointSizes: [Double] = [17, 34, 100]

    /// The box the colored pixels fill, in points from the top left corner of the image of `imageSize`.
    /// The center and size recorded at 17, 34 and 100 points are kept as parts of the natural size, and
    /// a line joins them in between. Nil for a name without a recorded box.
    static func box(of name: String, imageSize: CGSize, pointSize: Double, weight: Int, scale: Int) -> CGRect? {
        guard let text = nashiSymbolBoxes[name], let symbolWeight = UIImage.SymbolWeight(rawValue: weight),
              let symbolScale = UIImage.SymbolScale(rawValue: scale),
              let natural = SymbolNaturalSize.of(name, pointSize: pointSize, weight: symbolWeight, scale: symbolScale),
              let recording = SymbolRecordings.shared.of(name) else { return nil }
        let entries = text.split(separator: ",").map { $0.split(separator: " ").compactMap { Double($0) } }
        guard entries.count == recordedPointSizes.count, entries.allSatisfy({ $0.count == 4 }) else {
            fatalError("SymbolInk: not three boxes: \(text)")
        }
        // Center from the image's center, then size, each over the natural size.
        func parts(_ index: Int) -> [Double] {
            let size = recordedPointSizes[index], box = entries[index]
            let image = recording.values(pointSize: size, weight: 4, scale: 2)
            guard let base = SymbolNaturalSize.of(name, pointSize: size, weight: .regular, scale: .medium) else {
                fatalError("SymbolInk: no natural size of \(name)")
            }
            let width = Double(base.width) * 3, height = Double(base.height) * 3
            return [(box[0] + box[2] / 2 - image.w / 2) / width, (box[1] + box[3] / 2 - image.h / 2) / height,
                    box[2] / width, box[3] / height]
        }
        let above = recordedPointSizes.firstIndex { $0 >= pointSize } ?? recordedPointSizes.count - 1
        let below = max(above - 1, 0)
        let (low, high) = (recordedPointSizes[below], recordedPointSizes[above])
        let along = high > low ? min(max((pointSize - low) / (high - low), 0), 1) : 0
        let part = zip(parts(below), parts(above)).map { $0 + ($1 - $0) * along }
        let width = part[2] * natural.width, height = part[3] * natural.height
        return CGRect(x: imageSize.width / 2 + part[0] * natural.width - width / 2,
                      y: imageSize.height / 2 + part[1] * natural.height - height / 2, width: width, height: height)
    }
}
