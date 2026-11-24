// SPDX-License-Identifier: Apache-2.0

import Foundation

/// The accessibility attributes of one element: `frame` is `[x, y, width, height]`.
struct SnapshotAccessibility: Equatable, Sendable {
    var label: String?
    var value: String?
    var traits: UInt64
    var frame: [Double]

    var json: JSONValue {
        .object([
            "label": label.map { .string($0) } ?? .null,
            "value": value.map { .string($0) } ?? .null,
            "traits": traits <= UInt64(Int64.max) ? .integer(Int64(traits)) : .unsignedInteger(traits),
            "frame": numbers(frame),
        ])
    }
}

/// The layer attributes of one view. `transform` is the 16 components m11, m12, ... m44.
struct SnapshotLayer: Equatable, Sendable {
    var position: [Double]
    var bounds: [Double]
    var transform: [Double]
    var cornerRadius: Double
    var opacity: Double

    var json: JSONValue {
        .object([
            "position": numbers(position),
            "bounds": numbers(bounds),
            "transform": numbers(transform),
            "cornerRadius": .number(cornerRadius),
            "opacity": .number(opacity),
        ])
    }
}

/// The text of a view whose class has text.
struct SnapshotText: Equatable, Sendable {
    var string: String?
    var pointSize: Double?
}

/// A color of a view as far as public API tells it.
enum SnapshotColor: Equatable, Sendable {
    /// The view has no such color.
    case absent
    /// `[r, g, b, a]`.
    case rgba([Double])
    /// The view has a color that has no RGBA components, such as a pattern.
    case unconvertible

    static let unconvertibleName = "<unconvertible>"

    var json: JSONValue {
        switch self {
        case .absent: return .null
        case .rgba(let components): return numbers(components)
        case .unconvertible: return .string(SnapshotColor.unconvertibleName)
        }
    }
}

/// One node of a view hierarchy as observed through public API, before the class name is checked
/// against the documented classes. Rectangles are `[x, y, width, height]`.
struct SnapshotNode: Equatable, Sendable {
    var className: String
    var frame: [Double]
    var bounds: [Double]
    /// The view's bounds in the coordinate system of the snapshot's root view.
    var rootFrame: [Double]
    var isHidden: Bool
    var alpha: Double
    var backgroundColor: SnapshotColor
    var tintColor: SnapshotColor
    var text: SnapshotText?
    var layer: SnapshotLayer
    /// Present when the view is itself an accessibility element.
    var accessibility: SnapshotAccessibility?
    /// Present when the view lists accessibility elements of its own.
    var accessibilityElements: [SnapshotAccessibility]?
    var children: [SnapshotNode]

    /// The recorded form. A class that is not in `publicClassNames` is written as `"<private>"`
    /// and its text is left out; its children are kept.
    func json(publicClassNames: Set<String>) -> JSONValue {
        let isPublic = publicClassNames.contains(className)
        var members: [String: JSONValue] = [
            "class": .string(isPublic ? className : SnapshotNode.privateClassName),
            "frame": numbers(frame),
            "bounds": numbers(bounds),
            "rootFrame": numbers(rootFrame),
            "isHidden": .bool(isHidden),
            "alpha": .number(alpha),
            "backgroundColor": backgroundColor.json,
            "tintColor": tintColor.json,
            "layer": layer.json,
            "children": .array(children.map { $0.json(publicClassNames: publicClassNames) }),
        ]
        if isPublic, let text = text {
            members["text"] = .object([
                "string": text.string.map { .string($0) } ?? .null,
                "pointSize": text.pointSize.map { .number($0) } ?? .null,
            ])
        }
        if let accessibility = accessibility {
            members["accessibility"] = accessibility.json
        }
        if let accessibilityElements = accessibilityElements {
            members["accessibilityElements"] = .array(accessibilityElements.map { $0.json })
        }
        return .object(members)
    }

    static let privateClassName = "<private>"
}

private func numbers(_ values: [Double]) -> JSONValue {
    .array(values.map { .number($0) })
}

extension Recorder {
    /// Records a snapshot. Without the list of documented classes every node would be written as
    /// `"<private>"`, which the comparator does not compare, so that is an error of the host.
    func recordSnapshot(_ key: String, root: SnapshotNode) throws {
        if publicClassNames.isEmpty {
            throw ProbeKitError("snapshot(\"\(key)\"): the recorder was given no public class names, so no node could be compared")
        }
        try append(key: key, kind: "snapshot", value: root.json(publicClassNames: publicClassNames))
    }

    /// The size a snapshot gives its root view must be finite and not negative.
    static func check(snapshotSize width: Double, _ height: Double, key: String) throws {
        guard width.isFinite, height.isFinite, width >= 0, height >= 0 else {
            throw ProbeKitError("snapshot(\"\(key)\"): the size must be finite and not negative, not \(width) x \(height)")
        }
    }
}
