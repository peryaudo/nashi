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

/// One node of a view hierarchy as observed through public API, before the class name is checked
/// against the documented classes. Rectangles are `[x, y, width, height]`, colors `[r, g, b, a]`.
struct SnapshotNode: Equatable, Sendable {
    var className: String
    var frame: [Double]
    var bounds: [Double]
    /// The view's bounds in the coordinate system of the snapshot's root view.
    var rootFrame: [Double]
    var isHidden: Bool
    var alpha: Double
    var backgroundColor: [Double]?
    var tintColor: [Double]?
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
            "backgroundColor": backgroundColor.map(numbers) ?? .null,
            "tintColor": tintColor.map(numbers) ?? .null,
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
    func recordSnapshot(_ key: String, root: SnapshotNode) {
        append(key: key, kind: "snapshot", value: root.json(publicClassNames: publicClassNames))
    }
}
