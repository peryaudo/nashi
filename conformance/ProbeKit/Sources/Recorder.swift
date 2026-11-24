// SPDX-License-Identifier: Apache-2.0

import Foundation

/// Stops the probe with a message. A misuse of ProbeKit is an error of the probe, and it must
/// never turn into a result that could be compared.
func probeKitFailure(_ message: String) -> Never {
    fatalError("ProbeKit: " + message)
}

/// Collects what one probe observes and writes it as the result JSON.
///
/// The same source runs in the iOS simulator and on Linux; the two result documents are what the
/// comparator compares. The layout of the document is described in `conformance/ProbeKit/README.md`.
public final class Recorder: @unchecked Sendable {
    /// The version of the result document's layout.
    public static let schemaVersion = 1

    /// The probe's ID, for example `Combine/Operators/map_basic`.
    public let probeID: String

    /// Class names that have a page in the official documentation. A view of any other class is
    /// recorded by `snapshot` as `"<private>"`.
    public let publicClassNames: Set<String>

    /// The virtual clock of this probe run.
    public let clock = VirtualClock()

    private let lock = NSLock()
    private var entries: [(key: String, kind: String, value: JSONValue)] = []
    private var images: [(key: String, png: Data)] = []
    private var usedKeys: Set<String> = []

    public init(probeID: String, publicClassNames: Set<String> = []) {
        self.probeID = probeID
        self.publicClassNames = publicClassNames
    }

    /// Records a value under `key`. Any value that can be made into JSON is accepted (see
    /// `JSONValue.converting`); floating-point numbers are written rounded to 6 decimal places.
    /// A value that cannot be made into JSON, an empty key, or a key used twice stops the probe.
    public func record(_ key: String, _ value: Any?) {
        let converted: JSONValue
        do {
            converted = try JSONValue.converting(value)
        } catch {
            probeKitFailure("record(\"\(key)\"): \(error)")
        }
        append(key: key, kind: "value", value: converted)
    }

    func append(key: String, kind: String, value: JSONValue) {
        lock.lock()
        defer { lock.unlock() }
        claim(key)
        entries.append((key, kind, value))
    }

    /// Keeps the PNG of a screenshot. Screenshots never decide pass or fail, so the result document
    /// lists only their keys, apart from the records.
    func appendScreenshot(key: String, png: Data) {
        let allowed = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-"
        if key.hasPrefix(".") || !key.allSatisfy({ allowed.contains($0) }) {
            probeKitFailure("screenshot(\"\(key)\"): a screenshot key becomes a file name; use only letters, digits, '.', '_', and '-'")
        }
        lock.lock()
        defer { lock.unlock() }
        claim(key)
        images.append((key, png))
    }

    private func claim(_ key: String) {
        if key.isEmpty {
            probeKitFailure("a key must not be empty")
        }
        if !usedKeys.insert(key).inserted {
            probeKitFailure("the key \"\(key)\" was recorded twice")
        }
    }

    /// The screenshots taken so far, in order, for the host to hand to the oracle daemon.
    public var screenshots: [(key: String, png: Data)] {
        lock.lock()
        defer { lock.unlock() }
        return images
    }

    /// The result document.
    public var result: JSONValue {
        lock.lock()
        defer { lock.unlock() }
        return .object([
            "schema": .integer(Int64(Recorder.schemaVersion)),
            "probe": .string(probeID),
            "records": .array(entries.map { .object(["key": .string($0.key), "kind": .string($0.kind), "value": $0.value]) }),
            "screenshots": .array(images.map { .string($0.key) }),
        ])
    }

    /// The result document as the text that is stored and compared: pretty-printed, keys sorted,
    /// ending with a newline.
    public func resultJSON() -> String {
        result.serialized(pretty: true) + "\n"
    }
}
