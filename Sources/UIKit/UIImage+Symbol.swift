// SPDX-License-Identifier: Apache-2.0

// System symbol images: docs/spec/UIKit/SymbolLookup.md.
import Foundation
import CoreGraphics
internal import NashiRuntime

struct SymbolMetrics {
    let size: CGSize
    let insets: UIEdgeInsets
    let baseline: CGFloat

    /// The point size, the weight (1 to 9) and the scale (1 to 3) that `values` ask for.
    static func asked(_ values: SymbolValues, traits: UITraitCollection?)
        -> (pointSize: Double, weight: Int, scale: Int) {
        let requested = Double(values.pointSize ?? values.textStyle?.nashiPointSize(traits: traits) ?? 17)
        // Zero, negative and NaN point sizes are no point size.
        let pointSize = requested > 0 ? requested : 17
        let weight = values.weight != .unspecified ? values.weight
            : values.textStyle?.baseWeight.symbolWeight() ?? .regular
        let scale = values.scale == .unspecified || values.scale == .default ? .medium : values.scale
        // A raw value outside the cases sizes as the nearest case.
        return (pointSize, min(max(weight.rawValue, 1), 9), min(max(scale.rawValue, 1), 3))
    }

    /// The values of `name` under `values`, by the size rule. A name without a recorded size traps.
    static func of(_ name: String, _ values: SymbolValues, traits: UITraitCollection?) -> SymbolMetrics {
        let (pointSize, heft, step) = asked(values, traits: traits)
        guard let recording = SymbolRecordings.shared.of(name) else {
            nashiUnimplemented("UIImage.size of the symbol \(name), which has no recorded size")
        }
        if pointSize == .infinity {
            return SymbolMetrics(size: CGSize(width: CGFloat.infinity, height: .infinity),
                                 insets: UIEdgeInsets(top: .nan, left: 0, bottom: .nan, right: 0), baseline: .nan)
        }
        let v = recording.values(pointSize: pointSize, weight: heft, scale: step)
        return SymbolMetrics(size: CGSize(width: v.w / 3, height: v.h / 3),
                             insets: UIEdgeInsets(top: v.top / 3, left: v.left / 3, bottom: v.bottom / 3,
                                                  right: v.right / 3),
                             baseline: v.base / 3)
    }
}

extension UIFont.TextStyle {
    func nashiPointSize(traits: UITraitCollection?) -> CGFloat {
        let category = traits.flatMap { UIContentSizeCategory.sized.firstIndex(of: $0.preferredContentSizeCategory) }
        guard let metrics = metrics(category: category ?? Self.largeCategory) else {
            nashiUnimplemented("UIImage.SymbolConfiguration(textStyle: \(rawValue))")
        }
        return metrics.size
    }
}

/// The images the lookups have made: a second lookup of a name and configuration answers
/// the same object.
final class SymbolImageCache: @unchecked Sendable {
    struct Key: Hashable {
        let name: String
        let values: SymbolValues
        let traits: UITraitCollection?
        let locale: String?
    }
    static let shared = SymbolImageCache()
    private let lock = NSLock()
    private var images: [Key: UIImage] = [:]

    func image(_ key: Key, make: () -> UIImage) -> UIImage {
        lock.lock()
        defer { lock.unlock() }
        if let image = images[key] { return image }
        let image = make()
        images[key] = image
        return image
    }
}
