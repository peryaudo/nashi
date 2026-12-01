// SPDX-License-Identifier: Apache-2.0

import Foundation

/// A misuse of ProbeKit, or an input it cannot accept. Every public entry point turns one into a
/// stop of the probe; the checks themselves throw so that they can be tested.
struct ProbeKitError: Error, Equatable, CustomStringConvertible {
    var message: String

    init(_ message: String) {
        self.message = message
    }

    var description: String { message }
}

/// Stops the probe with a message. A misuse of ProbeKit is an error of the probe, and it must
/// never turn into a result that could be compared: a probe that crashes gets no golden on the
/// Mac and fails on Linux (PROMPT.md §7.2).
func probeKitFailure(_ message: String) -> Never {
    fatalError("ProbeKit: " + message)
}

/// Runs a check and stops the probe if it throws.
func stopOnError<Value>(_ body: () throws -> Value) -> Value {
    do {
        return try body()
    } catch {
        probeKitFailure("\(error)")
    }
}

/// Which rule of PROMPT.md §7.3 the comparator applies to a recorded value.
public enum RecordKind: String, Sendable {
    /// Exact, with 1e-6 for floating-point numbers.
    case value
    /// A frame, bounds, or position in points: every number may differ by one pixel.
    case geometry
    /// The RGBA components of a color, each 0...1 for sRGB: every number may differ by 1/255.
    case color
    /// The RGBA components, each 0...1, of points sampled from content the probe drew itself:
    /// every number may differ by 2/255.
    case sample
}

/// A text measurement, compared by the text rules of PROMPT.md §7.3: the lines and their
/// character ranges exactly, the sizes with a tolerance.
public struct TextMeasurement: Equatable, Sendable {
    public struct Line: Equatable, Sendable {
        /// The line's character range: the UTF-16 offset of its first character and its length.
        public var location: Int
        public var length: Int
        public var width: Double
        public var height: Double

        public init(location: Int, length: Int, width: Double, height: Double) {
            self.location = location
            self.length = length
            self.width = width
            self.height = height
        }
    }

    public var lines: [Line]
    public var width: Double
    public var height: Double

    public init(lines: [Line], width: Double, height: Double) {
        self.lines = lines
        self.width = width
        self.height = height
    }

    /// The recorded form. A size that is not a finite number of at least zero, or a range with a
    /// negative member, is an error: such a measurement could not be compared with a tolerance.
    func json() throws -> JSONValue {
        func size(_ value: Double, _ what: String) throws -> JSONValue {
            guard value.isFinite, value >= 0 else {
                throw ProbeKitError("the \(what) of a text measurement must be a finite number of at least zero, not \(value)")
            }
            return .number(value)
        }
        var recorded: [JSONValue] = []
        for (index, line) in lines.enumerated() {
            guard line.location >= 0, line.length >= 0 else {
                throw ProbeKitError("the range of line \(index) of a text measurement must not be negative, not (\(line.location), \(line.length))")
            }
            recorded.append(.object([
                "range": .array([.integer(Int64(line.location)), .integer(Int64(line.length))]),
                "width": try size(line.width, "width of line \(index)"),
                "height": try size(line.height, "height of line \(index)"),
            ]))
        }
        return .object(["lines": .array(recorded), "width": try size(width, "width"), "height": try size(height, "height")])
    }
}

/// Collects what one probe observes and writes it as the result JSON.
///
/// The same source runs in the iOS simulator and on Linux; the two result documents are what the
/// comparator compares. The contract for the document is `tools/comparator/README.md`;
/// `conformance/ProbeKit/README.md` says which part of it ProbeKit writes.
public final class Recorder: @unchecked Sendable {
    /// The version of the result document's layout: the `schema` that the contract in
    /// `tools/comparator/README.md` requires. It rises with every incompatible change of the
    /// document, together with that contract.
    public static let schemaVersion = 1

    /// The probe's ID, for example `Combine/Operators/map_basic`.
    public let probeID: String

    /// Class names that have a page in the official documentation. A view of any other class is
    /// recorded by `snapshot` as `"<private>"`.
    public let publicClassNames: Set<String>

    private let lock = ProbeLock()
    private var parts: [ObjectIdentifier: AnyObject] = [:]
    private var entries: [(key: String, kind: String, value: JSONValue)] = []
    private var images: [(key: String, png: Data)] = []
    private var usedKeys: Set<String> = []
    private var usedFileNames: Set<String> = []

    /// A probe ID that is not `<Module>/<Area>/<name>` stops the run.
    public init(probeID: String, publicClassNames: Set<String> = []) {
        stopOnError { try Recorder.check(probeID: probeID) }
        self.probeID = probeID
        self.publicClassNames = publicClassNames
    }

    /// The one object of the type `Part` that belongs to this recorder, made by `make` when it is
    /// first asked for. A source set outside the core keeps what it adds to a recorder here.
    func part<Part: AnyObject>(_ make: () -> Part) -> Part {
        lock.lock()
        defer { lock.unlock() }
        if let kept = parts[ObjectIdentifier(Part.self)] as? Part {
            return kept
        }
        let made = make()
        parts[ObjectIdentifier(Part.self)] = made
        return made
    }

    /// A probe ID has exactly three components of ASCII letters, digits, and `_`, as
    /// `tools/gen-registry` and the comparator require.
    static func check(probeID: String) throws {
        let allowed = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"
        let components = probeID.split(separator: "/", omittingEmptySubsequences: false)
        let wellFormed = components.count == 3 && components.allSatisfy { component in
            !component.isEmpty && component.allSatisfy { allowed.contains($0) }
        }
        if !wellFormed {
            throw ProbeKitError("the probe ID \"\(probeID)\" is not <Module>/<Area>/<name> made of letters, digits, and '_'")
        }
    }

    /// Records a value under `key`. Any value that can be made into JSON is accepted (see
    /// `JSONValue.converting`); floating-point numbers are written rounded to 6 decimal places.
    /// `kind` chooses the comparison rule and is `.value` unless the value is a geometry, a
    /// color, or sampled pixels.
    /// A value that cannot be made into JSON, a value that does not fit its kind, an empty key,
    /// or a key used twice stops the probe.
    public func record(_ key: String, _ value: Any?, as kind: RecordKind = .value) {
        stopOnError { try checkedRecord(key, value, as: kind) }
    }

    /// Records a text measurement under `key`. A measurement with a negative or non-finite
    /// member, an empty key, or a key used twice stops the probe.
    public func record(_ key: String, text: TextMeasurement) {
        stopOnError { try checkedRecord(key, text: text) }
    }

    func checkedRecord(_ key: String, _ value: Any?, as kind: RecordKind = .value) throws {
        let converted: JSONValue
        do {
            converted = try JSONValue.converting(value)
            try Recorder.check(converted, fits: kind)
        } catch {
            throw ProbeKitError("record(\"\(key)\"): \(error)")
        }
        try append(key: key, kind: kind.rawValue, value: converted)
    }

    func checkedRecord(_ key: String, text: TextMeasurement) throws {
        let converted: JSONValue
        do {
            converted = try text.json()
        } catch {
            throw ProbeKitError("record(\"\(key)\"): \(error)")
        }
        try append(key: key, kind: "text", value: converted)
    }

    /// A kind with a tolerance must have numbers for the tolerance to apply to, all of them
    /// finite, and sampled components must lie in 0...1: a byte value 0...255 would never be
    /// within 2/255.
    static func check(_ value: JSONValue, fits kind: RecordKind) throws {
        if kind == .value { return }
        var numbers: [Double] = []
        collectNumbers(of: value, into: &numbers)
        if numbers.isEmpty {
            throw ProbeKitError("a \(kind.rawValue) record must contain a number")
        }
        if kind == .sample, let outside = numbers.first(where: { !($0 >= 0 && $0 <= 1) }) {
            throw ProbeKitError("the components of a sample record must lie in 0...1, not \(outside); divide byte values by 255")
        }
        if let nonFinite = numbers.first(where: { !$0.isFinite }) {
            throw ProbeKitError("a \(kind.rawValue) record is compared with a tolerance, which \(nonFinite) cannot have; record it as a value")
        }
    }

    private static func collectNumbers(of value: JSONValue, into numbers: inout [Double]) {
        switch value {
        case .integer(let number): numbers.append(Double(number))
        case .unsignedInteger(let number): numbers.append(Double(number))
        case .number(let number): numbers.append(number)
        case .array(let elements):
            for element in elements { collectNumbers(of: element, into: &numbers) }
        case .object(let members):
            for member in members.values { collectNumbers(of: member, into: &numbers) }
        case .null, .bool, .string: break
        }
    }

    func append(key: String, kind: String, value: JSONValue) throws {
        lock.lock()
        defer { lock.unlock() }
        try claim(key)
        entries.append((key, kind, value))
    }

    /// The eight bytes every PNG file starts with.
    static let pngSignature: [UInt8] = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]

    /// Keeps the PNG of a screenshot. Screenshots never decide pass or fail, so the result document
    /// lists only their keys, apart from the records. The key becomes a file name, on file systems
    /// that may not tell upper case from lower case. Data that is not a PNG is an error.
    func appendScreenshot(key: String, png: Data) throws {
        let allowed = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-"
        if key.hasPrefix(".") || !key.allSatisfy({ allowed.contains($0) }) {
            throw ProbeKitError("screenshot(\"\(key)\"): a screenshot key becomes a file name; use only letters, digits, '.', '_', and '-', and do not start with '.'")
        }
        if !png.starts(with: Recorder.pngSignature) {
            throw ProbeKitError("screenshot(\"\(key)\"): the image is not a PNG (\(png.count) bytes)")
        }
        lock.lock()
        defer { lock.unlock() }
        if usedFileNames.contains(key.lowercased()) {
            throw ProbeKitError("screenshot(\"\(key)\"): another screenshot has this name, apart from letter case")
        }
        try claim(key)
        usedFileNames.insert(key.lowercased())
        images.append((key, png))
    }

    private func claim(_ key: String) throws {
        if key.isEmpty {
            throw ProbeKitError("a key must not be empty")
        }
        if !usedKeys.insert(key).inserted {
            throw ProbeKitError("the key \"\(key)\" was recorded twice")
        }
    }

    /// The screenshots taken so far, in order, for the host to hand to the oracle daemon.
    public var screenshots: [(key: String, png: Data)] {
        lock.lock()
        defer { lock.unlock() }
        return images
    }

    /// The result document. A probe that recorded nothing has checked nothing; its document
    /// would compare equal to any other empty one, so there is none. With `sourceSHA256` the
    /// document carries `source_sha256`, which must be 64 lowercase hexadecimal digits.
    func document(sourceSHA256: String? = nil) throws -> JSONValue {
        if let digest = sourceSHA256 {
            try Recorder.check(sourceSHA256: digest)
        }
        lock.lock()
        defer { lock.unlock() }
        if entries.isEmpty {
            throw ProbeKitError("the probe \(probeID) recorded nothing")
        }
        var members: [String: JSONValue] = [
            "schema": .integer(Int64(Recorder.schemaVersion)),
            "probe": .string(probeID),
            "records": .array(entries.map { .object(["key": .string($0.key), "kind": .string($0.kind), "value": $0.value]) }),
            "screenshots": .array(images.map { .string($0.key) }),
        ]
        if let digest = sourceSHA256 {
            members["source_sha256"] = .string(digest)
        }
        return .object(members)
    }

    /// The SHA-256 of a probe source as the comparator reads it: 64 lowercase hexadecimal digits.
    static func check(sourceSHA256 digest: String) throws {
        let allowed = "0123456789abcdef"
        guard digest.utf8.count == 64, digest.allSatisfy({ allowed.contains($0) }) else {
            throw ProbeKitError("the source SHA-256 \"\(digest)\" is not 64 lowercase hexadecimal digits")
        }
    }

    /// The result document as a value. Asking for the document of a probe that recorded nothing
    /// stops the run.
    public var result: JSONValue {
        stopOnError { try document() }
    }

    /// The result document as the text that is stored and compared: pretty-printed, keys sorted,
    /// ending with a newline. Asking for the document of a probe that recorded nothing stops the run.
    public func resultJSON() -> String {
        stopOnError { try document().serialized(pretty: true) + "\n" }
    }

    /// The result document with `source_sha256`, the SHA-256 of the bytes of the probe source in
    /// lowercase hexadecimal, which the comparator requires of every golden and result. A digest
    /// of another form stops the run, and so does a probe that recorded nothing.
    public func resultJSON(sourceSHA256: String) -> String {
        stopOnError { try document(sourceSHA256: sourceSHA256).serialized(pretty: true) + "\n" }
    }
}
