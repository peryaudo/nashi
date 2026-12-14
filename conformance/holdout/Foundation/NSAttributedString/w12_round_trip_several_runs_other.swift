// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func archiveNumber(_ number: NSNumber) -> [String: String] {
    ["kind": "number", "objCType": String(cString: number.objCType), "value": number.stringValue]
}

private func archiveError(_ error: Error) -> [String: Any] {
    let error = error as NSError
    return ["status": "error", "domain": error.domain, "code": error.code]
}

private func decodedValue(_ value: Any) -> [String: Any] {
    if let string = value as? String { return ["kind": "string", "value": string] }
    if let number = value as? NSNumber { return archiveNumber(number) }
    if let url = value as? URL { return ["kind": "url", "value": url.absoluteString] }
    if let date = value as? Date {
        return ["kind": "date", "seconds": date.timeIntervalSinceReferenceDate]
    }
    if let array = value as? [Any] { return ["kind": "array", "values": array.map(decodedValue)] }
    if let dictionary = value as? [String: Any] {
        return ["kind": "dictionary", "entries": dictionary.keys.sorted().map { key in
            ["key": key, "value": decodedValue(dictionary[key]!)]
        }]
    }
    return ["kind": "other"]
}

private func decodedRuns(_ result: NSAttributedString) -> [[String: Any]] {
    var runs: [[String: Any]] = []
    var start = 0
    let whole = NSRange(location: 0, length: result.length)
    while start < whole.length {
        var range = NSRange()
        let attributes = result.attributes(at: start, longestEffectiveRange: &range, in: whole)
        runs.append(["location": range.location, "length": range.length,
                     "attributes": attributes.keys.sorted { $0.rawValue < $1.rawValue }.map { key in
            ["key": key.rawValue, "value": decodedValue(attributes[key]!)]
        }])
        let end = NSMaxRange(range)
        guard end > start else { break }
        start = end
    }
    return runs
}

private func recordDecoded(_ key: String, _ original: NSAttributedString, _ r: Recorder,
                           read: () throws -> NSAttributedString?) {
    do {
        guard let result = try read() else {
            r.record(key, ["status": "nil"])
            return
        }
        r.record(key, ["status": "decoded", "text": result.string, "length": result.length,
                       "runs": decodedRuns(result), "equal": result.isEqual(to: original),
                       "mutable": result.isKind(of: NSMutableAttributedString.self)] as [String: Any])
    } catch {
        r.record(key, archiveError(error))
    }
}


private func roundTripOrdinary(_ key: String, _ original: NSAttributedString, _ r: Recorder) {
    recordDecoded(key, original, r) {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: false)
        let reader = try NSKeyedUnarchiver(forReadingFrom: data)
        reader.requiresSecureCoding = false
        defer { reader.finishDecoding() }
        return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSAttributedString
    }
}

private func roundTrip(_ key: String, _ original: NSAttributedString,
                       as expectedClass: NSAttributedString.Type, _ r: Recorder) {
    recordDecoded(key, original, r) {
        let data = try NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true)
        return try NSKeyedUnarchiver.unarchivedObject(ofClass: expectedClass, from: data)
    }
}

private func makeRuns(_ text: String, _ parts: [(Int, [NSAttributedString.Key: Any])])
    -> NSMutableAttributedString {
    let result = NSMutableAttributedString(string: text)
    var start = 0
    for (length, attributes) in parts {
        result.setAttributes(attributes, range: NSRange(location: start, length: length))
        start += length
    }
    return result
}

func probe_Foundation_NSAttributedString_w12_round_trip_several_runs_other(_ r: Recorder) {
    let k = NSAttributedString.Key("w.alt")
    let j = NSAttributedString.Key("w.extra")
    let mutable = makeRuns("starlit", [(1, [k: 4]), (3, [k: 8]), (3, [k: 9, j: "v"])])

    let immutable = NSAttributedString(attributedString: mutable)
    roundTrip("immutable", immutable, as: NSAttributedString.self, r)
    let mutableOriginal = mutable
    roundTrip("mutable", mutableOriginal, as: NSMutableAttributedString.self, r)
    roundTrip("mutable_as_immutable", mutableOriginal, as: NSAttributedString.self, r)
    roundTripOrdinary("immutable_ordinary", immutable, r)
    roundTripOrdinary("mutable_ordinary", mutableOriginal, r)
}
