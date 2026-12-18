// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

private enum FoundationFuzzInput {
    static func refuse(_ reason: String) -> Never {
        fatalError("NashiFuzz: unusable input: \(reason)")
    }

    static func read<T: Decodable>(_ type: T.Type) -> T {
        guard let path = ProcessInfo.processInfo.environment["NASHI_PROBE_INPUT"] else {
            refuse("NASHI_PROBE_INPUT is missing")
        }
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: path)
            guard attributes[.type] as? FileAttributeType == .typeRegular else {
                refuse("NASHI_PROBE_INPUT must name a regular file")
            }
            return try JSONDecoder().decode(type, from: Data(contentsOf: URL(fileURLWithPath: path)))
        } catch {
            refuse("cannot read or decode NASHI_PROBE_INPUT: \(error)")
        }
    }
}

private struct FoundationFuzzBatch: Decodable {
    struct Case: Decodable {
        let id: String
        let ops: [FoundationFuzzOperation]
        let operationInventory: Bool?
    }

    let fuzz: Int
    let module: String
    let cases: [Case]
}

private struct FoundationFuzzOperation: Decodable {
    enum Name: String, Decodable, CaseIterable {
        case arrayAdd, arrayRemove, arrayFind, arrayGet
        case dictSet, dictRemove, dictGet
        case stringSet, stringAppend, stringFind, stringUnit
        case kvcSet, kvcGet, observe, unobserve
    }

    let op: Name
    let text: String?
    let index: Int?
    let id: Int?
    let key: String?
    let initial: Bool?
    let prior: Bool?

    private enum CodingKeys: CodingKey {
        case op, text, index, id, key, initial, prior
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        op = try fields.decode(Name.self, forKey: .op)
        switch op {
        case .arrayAdd, .arrayRemove, .arrayFind, .dictSet, .stringSet, .stringAppend, .stringFind:
            text = try fields.decode(String.self, forKey: .text)
        case .kvcSet:
            text = try fields.decode(String?.self, forKey: .text)
        default:
            text = nil
        }
        switch op {
        case .dictSet, .dictRemove, .dictGet, .kvcSet, .kvcGet, .observe, .unobserve:
            let key = try fields.decode(String.self, forKey: .key)
            guard key == "label" || key == "other" else {
                FoundationFuzzInput.refuse("unknown key \(key)")
            }
            self.key = key
        default:
            key = nil
        }
        switch op {
        case .observe, .unobserve:
            let id = try fields.decode(Int.self, forKey: .id)
            guard (0...1).contains(id) else {
                FoundationFuzzInput.refuse("observer id must be 0 or 1")
            }
            self.id = id
        default:
            id = nil
        }
        if op == .observe {
            initial = try fields.decode(Bool.self, forKey: .initial)
            prior = try fields.decode(Bool.self, forKey: .prior)
        } else {
            initial = nil
            prior = nil
        }
        index = (op == .arrayGet || op == .stringUnit) ? try fields.decode(Int.self, forKey: .index) : nil
    }
}

private final class FoundationFuzzModel: NSObject {
    @objc dynamic var label: String? = "a"
    @objc dynamic var other: String? = "b"
}

private final class FoundationFuzzLog {
    var entries: [[String: Any]] = []
}

private final class FoundationFuzzObserver: NSObject {
    let id: Int
    let log: FoundationFuzzLog

    init(id: Int, log: FoundationFuzzLog) {
        self.id = id
        self.log = log
    }

    override func observeValue(forKeyPath keyPath: String?, of object: Any?,
                               change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        var entry: [String: Any] = ["observer": id, "key": keyPath as Any? ?? JSONValue.null]
        for key in [NSKeyValueChangeKey.oldKey, .newKey] {
            if let value = change?[key] as? String {
                entry[key.rawValue] = value
            } else if change?[key] is NSNull {
                entry[key.rawValue] = JSONValue.null
            }
        }
        if let kind = change?[.kindKey] as? NSNumber {
            entry["kind"] = kind.intValue
        }
        if let prior = change?[.notificationIsPriorKey] as? NSNumber {
            entry["prior"] = prior.boolValue
        }
        log.entries.append(entry)
    }
}

private func recordedFoundationFuzzString(_ value: Any?) -> Any {
    guard let value, !(value is NSNull) else { return JSONValue.null }
    if let text = value as? String { return text }
    return value
}

private func interpretFoundationFuzzCase(_ ops: [FoundationFuzzOperation]) -> [[String: Any]] {
    let array = NSMutableArray()
    let dict = NSMutableDictionary()
    let string = NSMutableString(string: "")
    let model = FoundationFuzzModel()
    let log = FoundationFuzzLog()
    let observers = (0...1).map { FoundationFuzzObserver(id: $0, log: log) }
    var active = [Set<String>(), Set<String>()]
    defer {
        for (id, keys) in active.enumerated() {
            for key in keys {
                model.removeObserver(observers[id], forKeyPath: key)
            }
        }
    }
    for step in ops {
        log.entries.append(["op": step.op.rawValue])
        var value: Any? = nil
        switch step.op {
        case .arrayAdd:
            array.add(step.text! as NSString)
            value = array.count
        case .arrayRemove:
            array.remove(step.text! as NSString)
            value = array.count
        case .arrayFind:
            let index = array.index(of: step.text! as NSString)
            value = index == NSNotFound ? JSONValue.null as Any : index
        case .arrayGet:
            let index = step.index!
            value = (0..<array.count).contains(index) ? recordedFoundationFuzzString(array.object(at: index)) : JSONValue.null
        case .dictSet:
            dict.setObject(step.text! as NSString, forKey: step.key! as NSString)
            value = dict.count
        case .dictRemove:
            dict.removeObject(forKey: step.key! as NSString)
            value = dict.count
        case .dictGet:
            value = recordedFoundationFuzzString(dict.object(forKey: step.key! as NSString))
        case .stringSet:
            string.setString(step.text!)
            value = string.length
        case .stringAppend:
            string.append(step.text!)
            value = string.length
        case .stringFind:
            let range = string.range(of: step.text!)
            value = range.location == NSNotFound ? JSONValue.null as Any : [range.location, range.length]
        case .stringUnit:
            let index = step.index!
            value = (0..<string.length).contains(index) ? Int(string.character(at: index)) as Any : JSONValue.null
        case .kvcSet:
            model.setValue(step.text.map { $0 as NSString }, forKey: step.key!)
        case .kvcGet:
            value = recordedFoundationFuzzString(model.value(forKey: step.key!))
        case .observe:
            let id = step.id!
            let key = step.key!
            if active[id].insert(key).inserted {
                var options: NSKeyValueObservingOptions = [.old, .new]
                if step.initial! { options.insert(.initial) }
                if step.prior! { options.insert(.prior) }
                model.addObserver(observers[id], forKeyPath: key, options: options, context: nil)
            }
        case .unobserve:
            let id = step.id!
            let key = step.key!
            if active[id].remove(key) != nil {
                model.removeObserver(observers[id], forKeyPath: key)
            }
        }
        if let value {
            log.entries.append(["value": value])
        }
    }
    return log.entries
}

private func foundationFuzzValidID(_ id: String) -> Bool {
    let bytes = id.utf8
    func firstByte(_ byte: UInt8) -> Bool {
        (48...57).contains(byte) || (65...90).contains(byte) || (97...122).contains(byte) || byte == 95
    }
    guard let first = bytes.first, firstByte(first), bytes.count <= 80 else { return false }
    return bytes.dropFirst().allSatisfy { firstByte($0) || $0 == 45 || $0 == 46 }
}

func probe_Foundation_Fuzz_Interpreter(_ r: Recorder) {
    let batch = FoundationFuzzInput.read(FoundationFuzzBatch.self)
    guard batch.fuzz == 1, batch.module == "Foundation" else {
        FoundationFuzzInput.refuse("expected a Foundation format 1 batch")
    }
    var ids = Set<String>()
    for item in batch.cases {
        guard item.operationInventory != true || item.ops.isEmpty else {
            FoundationFuzzInput.refuse("operation inventory requires empty ops")
        }
        guard foundationFuzzValidID(item.id),
              ids.insert(item.id).inserted else {
            FoundationFuzzInput.refuse("invalid or duplicate case id")
        }
    }
    r.record("fuzz", ["format": 1, "module": "Foundation", "cases": batch.cases.count])
    for item in batch.cases {
        let marker = "NashiFuzz: case \(item.id)\n".utf8CString
        let written = marker.withUnsafeBufferPointer { write(STDERR_FILENO, $0.baseAddress, $0.count - 1) }
        guard written == marker.count - 1 else {
            FoundationFuzzInput.refuse("could not write the case marker")
        }
        if item.operationInventory == true {
            r.record("case " + item.id, FoundationFuzzOperation.Name.allCases.map(\.rawValue).sorted())
        } else {
            r.record("case " + item.id, interpretFoundationFuzzCase(item.ops))
        }
    }
}
