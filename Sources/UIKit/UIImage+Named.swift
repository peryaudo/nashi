// SPDX-License-Identifier: Apache-2.0

// The images of the app's bundle: docs/spec/UIKit/UIImage.md, "Images of the app's bundle", and the
// built records of docs/spec/nashi/Resources.md.
import Foundation
internal import Synchronization
internal import NashiRuntime

// Only a protocol's initializer can answer with an instance that already exists, as a second lookup
// does; the protocol is not bound to a class, so that `self` can be assigned.
protocol ExistingImageAnswering {}

extension ExistingImageAnswering {
    init(answering image: UIImage) {
        guard let typed = image as? Self else { nashiUnimplemented("UIImage.init(named:) of a subclass") }
        self = typed
    }
}

extension UIImage: ExistingImageAnswering {}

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

    static func image(_ name: String, in bundle: Bundle?, traits: UITraitCollection?) -> UIImage? {
        let parts = name.split(separator: "/", omittingEmptySubsequences: false)
        let bundle = bundle ?? .main
        guard !name.contains("\0"), parts.allSatisfy({ !$0.isEmpty && $0 != "." && $0 != ".." }),
              let root = bundle.resourceURL else { return nil }
        let key = Key(root: root.path, name: name, dark: traits?.userInterfaceStyle == .dark)
        if let image = found.withLock({ $0[key] }) { return image }
        // An image set answers to its name with `.png` too, before a file of that name does.
        let stem = name.hasSuffix(".png") ? String(name.dropLast(4)) : name
        guard let loaded = catalogImage(name, root: root, dark: key.dark)
            ?? (stem == name ? nil : catalogImage(stem, root: root, dark: key.dark))
            ?? looseImage(stem, in: bundle) else { return nil }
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

    // Only a PNG file is found without its suffix.
    private static func looseImage(_ name: String, in bundle: Bundle) -> UIImage? {
        let type = [".jpg", ".jpeg"].first { name.hasSuffix($0) }
        let stem = type.map { String(name.dropLast($0.count)) } ?? name
        let own: CGFloat = stem.hasSuffix("@3x") ? 3 : stem.hasSuffix("@2x") ? 2 : 1
        for (suffix, scale) in [("@3x", 3), ("@2x", 2), ("", own), ("@1x", 1)] {
            let file = stem + suffix + (type ?? ".png")
            // The bundle's lookup also searches the language directories.
            if let path = bundle.path(forResource: file, ofType: nil),
               let data = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                return UIImage.nashiNamedImage(data: data, scale: scale, mode: .automatic)
            }
        }
        return nil
    }
}
