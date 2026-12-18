// SPDX-License-Identifier: Apache-2.0
import Foundation

final class ReentrantDate: NSDate, @unchecked Sendable {
    private let onRelease: () -> Void

    init(onRelease: @escaping () -> Void) {
        self.onRelease = onRelease
        super.init()
    }

    required init?(coder: NSCoder) { fatalError("not decoded") }

    deinit { onRelease() }
}

let store = NSUbiquitousKeyValueStore.default
let other = NSUbiquitousKeyValueStore()
if CommandLine.arguments[1] == "unentitled" {
    precondition(!store.synchronize())
    store.set(NSObject(), forKey: String(repeating: "a", count: 129))
    store.set(true, forKey: "flag")
    precondition(!store.bool(forKey: "flag") && other.dictionaryRepresentation.isEmpty)
    print("unentitled")
} else if CommandLine.arguments[1] == "long-key" {
    store.set(true, forKey: String(repeating: "😀", count: 65))
} else if CommandLine.arguments[1] == "invalid-value" {
    store.set(NSObject(), forKey: "invalid")
} else {
    precondition(store.synchronize() && store === NSUbiquitousKeyValueStore.default && store !== other)
    precondition(store.dictionaryRepresentation.isEmpty)
    store.set(true, forKey: "flag")
    precondition(other.bool(forKey: "flag") && store.string(forKey: "flag") == "1")
    precondition((store.object(forKey: "flag") as? NSNumber) === NSNumber(value: true))
    store.set(Int64.max, forKey: "integer")
    precondition(store.longLong(forKey: "integer") == .max)
    store.set(NSNumber(value: UInt64.max) as Any, forKey: "unsigned")
    precondition(store.longLong(forKey: "unsigned") == .max && store.bool(forKey: "unsigned"))
    for (text, expected) in [("9007199254740993", Int64(9_007_199_254_740_993)),
                             ("9007199254740993.9", 9_007_199_254_740_993),
                             ("-9007199254740993.1", -9_007_199_254_740_994),
                             ("2.67", 2), ("-2.67", -3),
                             ("9223372036854775806", .max - 1),
                             ("-9223372036854775807", .min + 1),
                             ("9223372036854775808", .max),
                             ("-9223372036854775809", .min), ("NaN", 0)] {
        store.set(NSDecimalNumber(string: text) as Any, forKey: "decimal-number")
        precondition(store.longLong(forKey: "decimal-number") == expected, text)
    }
    for (value, expected) in [(Double.nan, Int64(0)), (.infinity, .max), (-.infinity, .min)] {
        store.set(NSDecimalNumber(value: value) as Any, forKey: "decimal-number")
        precondition(store.longLong(forKey: "decimal-number") == expected)
    }
    store.set(-2.67, forKey: "fraction")
    precondition(store.longLong(forKey: "fraction") == -3)
    for (number, expected) in [(Double.nan, Int64(0)), (.infinity, .max), (-.infinity, .min),
                               (.greatestFiniteMagnitude, .max), (-.greatestFiniteMagnitude, .min)] {
        store.set(number, forKey: "number")
        precondition(store.longLong(forKey: "number") == expected)
        let result = store.double(forKey: "number")
        precondition(number.isNaN ? result.isNaN : result == number)
    }
    for (text, truth, integer, double) in [("YES", true, Int64(0), 0.0), (" 7", false, 7, 7),
                                          ("12abc", false, 0, 12), ("1e3", false, 0, 1000),
                                          ("nan", false, 0, 0), ("inf", false, 0, 0),
                                          ("7 ", false, 0, 7), ("9223372036854775808", false, 0, 9_223_372_036_854_775_808.0)] {
        store.set(text, forKey: "text")
        precondition(store.bool(forKey: "text") == truth)
        precondition(store.longLong(forKey: "text") == integer)
        precondition(store.double(forKey: "text") == double)
    }
    for (text, expected) in [("9223372036854775807", Int64.max),
                             ("-9223372036854775808", Int64.min),
                             ("-9223372036854775809", 0), ("7\t", 0)] {
        store.set(text, forKey: "decimal")
        precondition(store.longLong(forKey: "decimal") == expected)
    }
    for (text, expected) in [("true", true), ("1", true), (" YES", false),
                             ("YES ", false), (" YES ", false), ("\ttrue\n", false), (" 1 ", false)] {
        store.set(text, forKey: "boolean")
        precondition(store.bool(forKey: "boolean") == expected)
    }
    let composed = "é"
    let decomposed = "e\u{301}"
    store.set(Int64(3), forKey: composed)
    precondition(store.longLong(forKey: decomposed) == 3)
    store.set(Int64(4), forKey: decomposed)
    precondition(store.longLong(forKey: composed) == 4 && store.longLong(forKey: decomposed) == 4)
    precondition(store.dictionaryRepresentation.keys.filter { $0 == composed }.count == 1)
    store.removeObject(forKey: decomposed)
    precondition(store.object(forKey: composed) == nil)
    let mutable = NSMutableArray()
    mutable.add("first")
    store.set(mutable as Any, forKey: "array")
    mutable.add("second")
    precondition(store.array(forKey: "array") as? [String] == ["first"])
    precondition(!(store.object(forKey: "array") is NSMutableArray))
    let data = Data([1, 2, 3])
    store.set(data, forKey: "data")
    store.set(["nested": [data]], forKey: "dictionary")
    precondition(store.data(forKey: "data") == data && store.data(forKey: "dictionary") == nil)
    precondition(store.dictionary(forKey: "dictionary")?["nested"] as? [Data] == [data])
    let date = Date(timeIntervalSinceReferenceDate: 123.5)
    store.set(date as Any, forKey: "date")
    precondition(store.object(forKey: "date") as? Date == date && store.string(forKey: "date") == nil)
    autoreleasepool {
        store.set(ReentrantDate {
            let current = NSUbiquitousKeyValueStore.default
            precondition(current.longLong(forKey: "replaced-date") == 5)
            current.set(true, forKey: "replacement-released")
        } as Any, forKey: "replaced-date")
    }
    precondition(!store.bool(forKey: "replacement-released"))
    store.set(Int64(5), forKey: "replaced-date")
    precondition(store.bool(forKey: "replacement-released"))
    autoreleasepool {
        store.set(ReentrantDate {
            let current = NSUbiquitousKeyValueStore.default
            precondition(current.object(forKey: "removed-date") == nil)
            current.set(true, forKey: "removal-released")
        } as Any, forKey: "removed-date")
    }
    precondition(!store.bool(forKey: "removal-released"))
    store.removeObject(forKey: "removed-date")
    precondition(store.bool(forKey: "removal-released"))
    let snapshot = store.dictionaryRepresentation
    for key in snapshot.keys { store.removeObject(forKey: key) }
    precondition(store.dictionaryRepresentation.isEmpty && snapshot["flag"] != nil)
    store.set("a", forKey: "nil")
    store.set(nil as String?, forKey: "nil")
    precondition(store.object(forKey: "nil") == nil)
    store.set(data, forKey: "nil")
    store.set(nil as Data?, forKey: "nil")
    precondition(store.object(forKey: "nil") == nil)
    store.set(["first"] as [Any], forKey: "nil")
    store.set(nil as [Any]?, forKey: "nil")
    precondition(store.object(forKey: "nil") == nil)
    store.set(["nested": data] as [String: Any], forKey: "nil")
    store.set(nil as [String: Any]?, forKey: "nil")
    precondition(store.object(forKey: "nil") == nil)
    store.set(true, forKey: "nil")
    store.set(nil as Any?, forKey: "nil")
    precondition(store.object(forKey: "nil") == nil)
    let key = String(repeating: "😀", count: 64)
    store.set(true, forKey: key)
    precondition(store.bool(forKey: key))
    store.removeObject(forKey: key)
    store.removeObject(forKey: key + "a")

    final class Observer: @unchecked Sendable {
        var count = 0
    }
    let observer = Observer()
    let token = NotificationCenter.default.addObserver(forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
                                                       object: store, queue: nil) { note in
        precondition((note.object as? NSUbiquitousKeyValueStore) === NSUbiquitousKeyValueStore.default)
        precondition(note.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int == NSUbiquitousKeyValueStoreQuotaViolationChange)
        precondition(note.userInfo?[NSUbiquitousKeyValueStoreChangedKeysKey] == nil)
        _ = NSUbiquitousKeyValueStore.default.dictionaryRepresentation
        observer.count += 1
    }
    let limit = 1_048_576
    store.set(Data(count: limit), forKey: "full")
    precondition(store.data(forKey: "full")?.count == limit && observer.count == 0)
    store.set(Data(count: limit + 1), forKey: "full")
    precondition(store.data(forKey: "full")?.count == limit && observer.count == 1)
    store.set(true, forKey: "extra")
    precondition(store.object(forKey: "extra") == nil && observer.count == 2)
    store.set(["k": Data(count: limit - 1)], forKey: "full")
    precondition(store.dictionary(forKey: "full")?["k"] as? Data == Data(count: limit - 1))
    store.removeObject(forKey: "full")
    store.set([Data(count: limit / 2), Data(count: limit / 2)], forKey: "array")
    precondition(store.array(forKey: "array")?.count == 2 && observer.count == 2)
    store.removeObject(forKey: "array")
    store.set(String(repeating: "é", count: limit / 2), forKey: "string")
    precondition(store.string(forKey: "string")?.utf8.count == limit && observer.count == 2)
    store.removeObject(forKey: "string")
    for index in 0..<1024 { store.set(false, forKey: "key\(index)") }
    store.set(true, forKey: "key0")
    store.set(true, forKey: "extra")
    precondition(store.dictionaryRepresentation.count == 1024 && store.bool(forKey: "key0"))
    precondition(store.object(forKey: "extra") == nil && observer.count == 3)
    precondition(store.synchronize() && observer.count == 3)
    NotificationCenter.default.removeObserver(token)
    print("entitled")
}
