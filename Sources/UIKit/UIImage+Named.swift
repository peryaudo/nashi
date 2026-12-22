// SPDX-License-Identifier: Apache-2.0

// The images of the app's bundle: docs/spec/UIKit/UIImage.md, "Images of the app's bundle", and the
// built records of docs/spec/nashi/Resources.md.
import Foundation
internal import Synchronization
internal import NashiRuntime

/// Only a protocol's initializer can answer with an image that already exists, as a second lookup does.
public protocol _NashiNamedImageLookup {}

// Not bound to a class: `self` can be assigned only then.
extension _NashiNamedImageLookup {
    public init?(named name: String) {
        guard let image = NamedImages.image(name, in: nil, traits: nil) else { return nil }
        self = NamedImages.typed(image)
    }

    public init?(named name: String, in bundle: Bundle?, compatibleWith traitCollection: UITraitCollection?) {
        guard let image = NamedImages.image(name, in: bundle, traits: traitCollection) else { return nil }
        self = NamedImages.typed(image)
    }

    public init?(named name: String, in bundle: Bundle?, with configuration: UIImage.Configuration?) {
        guard configuration == nil else { nashiUnimplemented("UIImage.init(named:in:with:)") }
        guard let image = NamedImages.image(name, in: bundle, traits: nil) else { return nil }
        self = NamedImages.typed(image)
    }

    public init(imageLiteralResourceName name: String) {
        guard let image = NamedImages.image(name, in: nil, traits: nil) else {
            preconditionFailure("UIImage(imageLiteralResourceName:): the app's bundle has no image \(name)")
        }
        self = NamedImages.typed(image)
    }
}

enum NamedImages {
    private struct Key: Hashable {
        let root: String
        let name: String
        let dark: Bool
    }

    private struct Record: Decodable {
        struct Variant: Decodable {
            let scale: Int
            let appearance: String
            let filename: String
        }
        let renderingIntent: String
        let images: [Variant]
    }

    private static let found = Mutex<[Key: UIImage]>([:])

    static func typed<T>(_ image: UIImage) -> T {
        guard let typed = image as? T else { nashiUnimplemented("UIImage.init(named:) of a subclass") }
        return typed
    }

    static func image(_ name: String, in bundle: Bundle?, traits: UITraitCollection?) -> UIImage? {
        let parts = name.split(separator: "/", omittingEmptySubsequences: false)
        guard !name.contains("\0"), parts.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }),
              let root = (bundle ?? .main).resourceURL else { return nil }
        let key = Key(root: root.path, name: name, dark: traits?.userInterfaceStyle == .dark)
        if let image = found.withLock({ $0[key] }) { return image }
        // An image set answers to its name with `.png` too, before a file of that name does.
        let stem = name.hasSuffix(".png") ? String(name.dropLast(4)) : name
        guard let loaded = catalogImage(name, root: root, dark: key.dark)
            ?? (stem == name ? nil : catalogImage(stem, root: root, dark: key.dark))
            ?? looseImage(stem, root: root) else { return nil }
        return found.withLock {
            if let first = $0[key] { return first }
            $0[key] = loaded
            return loaded
        }
    }

    private static func catalogImage(_ name: String, root: URL, dark: Bool) -> UIImage? {
        let catalog = root.appendingPathComponent("NashiImages")
        guard let data = try? Data(contentsOf: catalog.appendingPathComponent(name + ".plist")) else { return nil }
        guard let record = try? PropertyListDecoder().decode(Record.self, from: data) else {
            preconditionFailure("the built record of the image set \(name) is malformed")
        }
        var variants = record.images.filter { $0.appearance == (dark ? "dark" : "light") }
        if variants.isEmpty { variants = record.images.filter { $0.appearance == "any" } }
        // The screen's scale is 3, the largest a set holds: the largest present is the nearest.
        guard let variant = variants.max(by: { $0.scale < $1.scale }),
              let bytes = try? Data(contentsOf: catalog.appendingPathComponent(name + ".imageset")
                  .appendingPathComponent(variant.filename)) else { return nil }
        let mode: UIImage.RenderingMode
        switch record.renderingIntent {
        case "template": mode = .alwaysTemplate
        case "original": mode = .alwaysOriginal
        default: mode = .automatic
        }
        return UIImage.nashiNamedImage(data: bytes, scale: CGFloat(variant.scale), mode: mode)
    }

    private static func looseImage(_ stem: String, root: URL) -> UIImage? {
        let own: CGFloat = stem.hasSuffix("@3x") ? 3 : stem.hasSuffix("@2x") ? 2 : 1
        for (suffix, scale) in [("@3x", 3), ("@2x", 2), ("", own), ("@1x", 1)] {
            if let data = try? Data(contentsOf: root.appendingPathComponent(stem + suffix + ".png")) {
                return UIImage.nashiNamedImage(data: data, scale: scale, mode: .automatic)
            }
        }
        return nil
    }
}
