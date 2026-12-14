// SPDX-License-Identifier: Apache-2.0
// The program Arrays: NSArray and NSMutableArray on the Nashi target (Sources/Foundation/Array,
// docs/spec/Foundation/NSArray.md). The expected values are those the oracle recorded for the
// probes of Foundation/NSArray named beside each check, with the same inputs. Without an argument
// it prints one line for every check that fails and, last, the number of checks made, which the
// test states. With an argument it reaches the member the argument names and must not come back.

import Foundation

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    ATCheck(holds ? 1 : 0, what, "main.swift", line)
}

func strs(_ values: [String]) -> NSArray { NSArray(array: values) }
func mstrs(_ values: [String]) -> NSMutableArray { NSMutableArray(array: values) }
func nums(_ values: [Int]) -> NSArray { NSArray(array: values) }
func texts(_ array: NSArray) -> [String] { (0..<array.count).map { (array.object(at: $0) as? String) ?? "?" } }
func textsOf(_ objects: [Any]) -> [String] { objects.map { ($0 as? String) ?? "?" } }
func ints(_ array: NSArray) -> [Int] { (0..<array.count).map { (array.object(at: $0) as? NSNumber)?.intValue ?? -1 } }
func byInt(_ x: Any, _ y: Any) -> ComparisonResult { (x as! NSNumber).compare(y as! NSNumber) }
func isMutable(_ object: AnyObject) -> Bool { object.isKind(of: NSMutableArray.self) }

/// An object that counts the copies made of it, each of which is a new object equal to it.
final class CopyBox: NSObject, NSCopying {
    let value: Int
    var copies = 0
    init(_ value: Int) { self.value = value }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return CopyBox(value)
    }
    override func isEqual(_ object: Any?) -> Bool { (object as? CopyBox)?.value == value }
    override var hash: Int { value }
}

/// An object whose hash is the value it is made with.
final class Hashed: NSObject {
    let value: Int
    init(_ value: Int) { self.value = value }
    override var hash: Int { value }
}

/// An object with a value to sort by and a tag to tell equal values apart.
final class Tagged: NSObject {
    let value: Int
    let tag: Int
    init(_ value: Int, tag: Int) {
        self.value = value
        self.tag = tag
    }
}

if CommandLine.arguments.count > 1 {
    let what = CommandLine.arguments[1]
    let a = strs(["a", "b", "c"])
    let m = mstrs(["a", "b", "c"])
    switch what {
    case "value-for-key": _ = nums([1]).value(forKey: "length")
    case "index-at-count": _ = a.object(at: 3)
    case "capacity-negative": _ = NSMutableArray(capacity: -CommandLine.arguments.count)
    case "enumerate-beyond": a.enumerateObjects(at: IndexSet([1, 3]), options: [], using: { _, _, _ in })
    case "insert-mismatch": m.insert(["x", "y"], at: IndexSet([1]))
    case "remove-beyond": m.removeObjects(at: IndexSet([1, 9]))
    case "replace-mismatch": m.replaceObjects(at: IndexSet([0, 1]), with: ["x"])
    case "exchange-at-count": m.exchangeObject(at: 0, withObjectAt: 3)
    case "add-while-enumerating": for x in m { m.add(x) }
    case "remove-while-enumerating": for _ in m { m.removeObject(at: 0) }
    case "paths-number": _ = NSArray(array: ["a.txt", 7, "b.txt"]).pathsMatchingExtensions(["txt"])
    default: break
    }
    print("returned from \(what)")
    exit(0)
}

// Creating (C10, C6, C8, C9).
let grown = NSMutableArray(capacity: 2)
for i in 0..<20 { grown.add(i) }
check(grown.count == 20 && (grown.lastObject as? NSNumber)?.intValue == 19, "c10_capacity_grows")
let copyBoxes = [CopyBox(1), CopyBox(2), CopyBox(3)]
let copiedItems = NSArray(array: copyBoxes, copyItems: true)
check(copyBoxes.map { $0.copies } == [1, 1, 1], "c6_copyItems_true_new: one copy of each element")
check((0..<3).allSatisfy { (copiedItems.object(at: $0) as AnyObject) !== copyBoxes[$0] && copyBoxes[$0].isEqual(copiedItems.object(at: $0)) },
      "c6_copyItems_true_new: equal elements that are not the same")
let fromImmutable = NSMutableArray(array: strs(["a", "b", "c"]))
check(isMutable(fromImmutable) && fromImmutable.count == 3, "c8_mutable_from_immutable")
let literal: NSArray = ["a", 1]
check(literal.count == 2 && (literal[0] as? String) == "a" && (literal[1] as? NSNumber)?.intValue == 1, "the array literal")
check(NSArray(objects: "a", "b").count == 2 && NSArray(object: "a").count == 1, "init(objects:) and init(object:)")
let pointed: [AnyObject] = ["p" as NSString, "q" as NSString]
let fromPointer = pointed.withUnsafeBufferPointer { NSMutableArray(objects: $0.baseAddress!, count: 2) }
check(isMutable(fromPointer) && texts(fromPointer) == ["p", "q"], "init(objects:count:) of the mutable class")

// Reading and finding (G4, I1, I2, I12, I13, Q5).
check(textsOf(strs(["a", "b", "c", "d", "e"]).objects(at: IndexSet([0, 2, 4]))) == ["a", "c", "e"], "g4_objects_at_set")
check(NSNotFound == Int.max, "i1_notfound_is_int_max")
check(strs(["a", "b", "a", "b"]).index(of: "a", in: NSRange(location: 1, length: 2)) == 2, "i2_index_of_in_a_1_2")
let sorted = nums([1, 3, 5, 5, 5, 7, 9])
let whole = NSRange(location: 0, length: 7)
check(sorted.index(of: 5, inSortedRange: whole, options: .lastEqual, usingComparator: byInt) == 4, "i12_find_5_last")
check(sorted.index(of: 4, inSortedRange: whole, options: .insertionIndex, usingComparator: byInt) == 2, "i13_insertion_absent_4")
check(sorted.index(of: 5, inSortedRange: whole, options: .insertionIndex, usingComparator: byInt) == 4, "i13_insertion_present_5")
let equalRuns: [([Int], NSRange, Int, String)] = [
    ([1, 5, 5, 9], NSRange(location: 0, length: 4), 2, "len2"),
    ([0, 1, 5, 5, 5, 5, 5, 5, 8, 9], NSRange(location: 0, length: 10), 4, "len6"),
    ([5, 5, 5, 5, 5, 5, 5, 5, 9], NSRange(location: 0, length: 9), 4, "len8_start"),
    ([1, 2, 3, 4, 5, 5, 5, 5, 5], NSRange(location: 0, length: 9), 8, "len5_end"),
    ([5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5], NSRange(location: 2, length: 7), 6, "len10_sub"),
]
check(equalRuns.allSatisfy { run in
    [[], NSBinarySearchingOptions.insertionIndex].allSatisfy {
        nums(run.0).index(of: 5, inSortedRange: run.1, options: $0, usingComparator: byInt) == run.2
    }
}, "i12_exact_none_* and i13_exact_insertion_*")
var pairs: [[Int]] = []
let traced = nums([1, 5, 5, 5, 5, 5, 5, 5, 5, 9]).index(of: 5, inSortedRange: NSRange(location: 0, length: 10), options: [], usingComparator: { x, y in
    pairs.append([(x as! NSNumber).intValue, (y as! NSNumber).intValue])
    return byInt(x, y)
})
check(traced == 8 && pairs == [[5, 5]], "i12_trace_none_run8")
/// The index (-1 for NSNotFound) and the elements the comparator got, in order (N14).
func trace(_ values: [Int], from start: Int, _ target: Int, _ options: NSBinarySearchingOptions) -> [Int] {
    var probed: [Int] = []
    let range = NSRange(location: start, length: values.count - start)
    let index = nums(values).index(of: target, inSortedRange: range, options: options, usingComparator: { x, y in
        probed.append((x as! NSNumber).intValue)
        return byInt(x, y)
    })
    return [index == NSNotFound ? -1 : index] + probed
}
let evens = [0, 2, 4, 6, 8]
check(trace(evens, from: 0, 3, []) == [-1, 8, 4, 2, 2], "i12_sweep_distinct_none 5/0/3")
check(trace(evens, from: 0, 2, .firstEqual) == [1, 8, 4, 2, 0], "i12_sweep_distinct_first 5/0/2")
check(trace(evens, from: 0, 4, .lastEqual) == [2, 8, 4, 6, 4], "i12_sweep_distinct_last 5/0/4")
check(trace(evens, from: 0, 9, .insertionIndex) == [5, 8, 8], "i13_sweep_distinct_insertion 5/0/9")
let runOf4 = [-100, -100, -100, 1, 1, 5, 5, 5, 5, 9, 9, 9, 9]
check(trace(runOf4, from: 3, 5, .firstEqual) == [5, 9, 5, 5, 1, 1], "i12_sweep_runs_first 1024/3/5")
check(trace(runOf4, from: 3, 5, .lastEqual) == [8, 9, 5, 9, 5, 5], "i12_sweep_runs_last 1024/3/5")
check(trace(runOf4, from: 3, 5, []) == [7, 9, 5], "i12_sweep_runs_none 1024/3/5")
check(strs(["a", "b", "c"]).firstObjectCommon(with: ["c", "b"]) as? String == "b", "q5_common_strings")

// Enumerating (E2, E5, E8).
var reversed: [String] = []
var reversedIndexes: [Int] = []
strs(["a", "b", "c", "d", "e"]).enumerateObjects(options: .reverse, using: { x, i, _ in
    reversed.append((x as? String) ?? "?")
    reversedIndexes.append(i)
})
check(reversed == ["e", "d", "c", "b", "a"] && reversedIndexes == [4, 3, 2, 1, 0], "e2_options_reverse")
var unnamed: [Int] = []
strs(["a", "b", "c", "d", "e"]).enumerateObjects(options: NSEnumerationOptions(rawValue: 1 << 20), using: { _, i, _ in unnamed.append(i) })
check(unnamed == [0, 1, 2, 3, 4], "e5_unnamed_option_bit")
let backwards = strs(["a", "b", "c"]).reverseObjectEnumerator()
check((0..<5).map { _ in backwards.nextObject() as? String } == ["c", "b", "a", nil, nil], "e8_reverse_next")
var iterated: [String] = []
for element in strs(["x", "y"]) { iterated.append((element as? String) ?? "?") }
check(iterated == ["x", "y"] && strs(["x", "y"]).underestimatedCount == 2, "for-in and underestimatedCount")

// Equality, hash, copying (Q4, Q6).
check(NSArray().hash == 0 && nums(Array(0..<100)).hash == 100, "q4_hash_is_count")
let immutable = strs(["a", "b", "c"])
check((immutable.copy() as AnyObject) === immutable, "q6_copy_immutable: the copy is the array itself")
let changing = mstrs(["a", "b", "c"])
let snapshot = changing.copy() as AnyObject
changing.add("d")
check(snapshot !== changing && !isMutable(snapshot) && (snapshot as! NSArray).count == 3, "q6_copy_mutable")
check(strs(["a", "b"]).isEqual(to: ["a", "b"]) && !strs(["a", "b"]).isEqual(to: ["b", "a"]), "isEqual(to:) in order")

// Deriving (W3, W5).
check(textsOf(strs(["a", "b", "c", "d", "e"]).subarray(with: NSRange(location: 1, length: 3))) == ["b", "c", "d"], "w3_subarray_1_3")
let derivedFrom: NSArray = mstrs(["b", "a"])
let derived = [derivedFrom.adding("c") as NSArray, derivedFrom.subarray(with: NSRange(location: 0, length: 1)) as NSArray,
               derivedFrom.objects(at: IndexSet([0])) as NSArray]
check(derived.allSatisfy { !isMutable($0) && ($0.copy() as AnyObject) === $0 }, "w5_derived_class_mutable")
check(textsOf(strs(["a"]).addingObjects(from: ["b", "c"])) == ["a", "b", "c"], "addingObjects(from:)")

// Sorting (S2, S8).
let tagged = NSArray(array: (0..<8).map { Tagged($0 % 2 == 0 ? 1 : 2, tag: $0) })
let stable = tagged.sortedArray(options: .stable, usingComparator: { x, y in
    let (l, r) = ((x as! Tagged).value, (y as! Tagged).value)
    return l < r ? .orderedAscending : (l > r ? .orderedDescending : .orderedSame)
})
check(stable.map { ($0 as! Tagged).tag } == [0, 2, 4, 6, 1, 3, 5, 7], "s2_stable_tags")
check(nums([1, 2, 3]).sortedArrayHint.count == 12, "s8_hint_three")
check([UInt8](NSArray(array: [Hashed(30), Hashed(10), Hashed(20)]).sortedArrayHint) == [30, 0, 0, 0, 10, 0, 0, 0, 20, 0, 0, 0], "s8_hint_bytes_unsorted")
check([UInt8](NSArray(array: [Hashed(0x1_2345_6789)]).sortedArrayHint) == [0x89, 0x67, 0x45, 0x23], "s8_hint_bytes_wide")
check([UInt8](NSArray(array: [Hashed(-2)]).sortedArrayHint) == [0xfe, 0xff, 0xff, 0xff], "s8_hint_bytes_negative")
let toSort = NSMutableArray(array: [3, 1, 2])
toSort.sort(comparator: byInt)
check(ints(toSort) == [1, 2, 3], "sort(comparator:)")

// Text and paths (T1, T2, T3, T4, T5, T6, T8, T10, T11).
check(strs(["a", "b", "c"]).componentsJoined(by: ", ") == "a, b, c", "t1_join_comma_space")
check(NSArray(array: ["a", ATBox()]).componentsJoined(by: "|") == "a|BOX", "t2_join_described_box")
let debugArray = strs(["a", "b c"])
let debugAddress = String(UInt(bitPattern: Unmanaged.passUnretained(debugArray).toOpaque()), radix: 16)
let expectedDebugText = "<__NSArrayI 0x\(debugAddress)>(\na,\nb c\n)\n"
check(debugArray.debugDescription == expectedDebugText && String(reflecting: debugArray) == expectedDebugText,
      "NSArray debug description and reflection include the class, address and unquoted elements")
check(strs(["a", "b"]).description == "(\n    a,\n    b\n)", "t3_description_strings")
check(strs(["a\"b"]).description == "(\n    \"a\\\"b\"\n)", "t3_description_string_quote")
check(NSArray(array: [1, 2.5, true] as [Any]).description == "(\n    1,\n    \"2.5\",\n    1\n)", "t3_description_numbers")
check(NSArray(array: [strs(["a", "b"])]).description == "(\n        (\n        a,\n        b\n    )\n)", "t4_description_nested")
check(NSArray(array: [1234.5, 7] as [Any]).description(withLocale: Locale(identifier: "de_DE")) == "(\n    \"1234.5\",\n    7\n)", "t5_locale_de_DE")
check(NSArray(array: [strs(["a", "b"])]).description(withLocale: nil, indent: 1)
      == "    (\n                (\n            a,\n            b\n        )\n    )", "t6_indent_1_nested")
let letters = [ATOnlyD(), ATWithL(), ATWithI()].map { object -> String in
    NSArray(object: object).description(withLocale: Locale(identifier: "en_US_POSIX"), indent: 0)
}
check(letters.allSatisfy { $0 == "(\n    D\n)" }, "t8_order_withLocale_indent_locale")
let mirror = strs(["a", "b", "c"]).customMirror
check(mirror.children.count == 3 && mirror.displayStyle == .collection && mirror.children.allSatisfy { $0.label == nil }
      && mirror.subjectType != NSArray.self, "t10_mirror_strings")
check(strs(["a.txt", "b.TXT", "c.png", "d", "e.txt.bak", ".txt", "dir/f.txt", "g."]).pathsMatchingExtensions(["txt", "png"])
      == ["a.txt", "c.png", "dir/f.txt"], "t11_paths_txt_png")

// Changing a mutable array (M4, M10, M20, M21, M23).
let inserted = mstrs(["one", "two", "three", "four"])
inserted.insert(["a", "b", "c"], at: IndexSet([1, 2, 4]))
check(texts(inserted) == ["one", "a", "b", "two", "c", "three", "four"], "m4_insert_set_abc_1_2_4")
let removed = mstrs(["one", "a", "two", "b", "three", "four"])
removed.removeObjects(at: IndexSet([1, 3]))
check(texts(removed) == ["one", "two", "three", "four"], "m10_removeObjects_at_example")
let replaced = mstrs(["a", "b", "c", "d"])
replaced.replaceObjects(in: NSRange(location: 1, length: 2), withObjectsFrom: ["x", "y", "z"] as [Any])
check(texts(replaced) == ["a", "x", "y", "z", "d"], "m20_replace_range_1_2_xyz")
let ranged = mstrs(["a", "b", "c", "d"])
ranged.replaceObjects(in: NSRange(location: 1, length: 1), withObjectsFrom: ["p", "q", "r", "s"], range: NSRange(location: 1, length: 2))
check(texts(ranged) == ["a", "q", "r", "c", "d"], "m21_replace_ranges_1_1_1_2")
let exchanged = mstrs(["a", "b", "c"])
exchanged.exchangeObject(at: 0, withObjectAt: 2)
check(texts(exchanged) == ["c", "b", "a"], "m23_exchange_0_2")
let emptied = NSMutableArray()
emptied.removeLastObject()
check(emptied.count == 0, "m7_removeLast_empty")
let subscripted = mstrs(["a"])
subscripted[1] = "b"
check(texts(subscripted) == ["a", "b"], "m25_subscript_set_at_count")

// Bridging (B5).
let swift: [String] = ["a", "b"]
check((swift as NSArray) as? [String] == swift && (mstrs(["a"]) as! [String]) == ["a"], "an Array to an NSArray and back")

// Property lists in files (F1 to F9).
func code(_ body: () throws -> Void) -> Int? {
    do {
        try body()
        return nil
    } catch {
        return (error as NSError).domain == NSCocoaErrorDomain ? (error as NSError).code : -1
    }
}

func fileChecks() {
    let place = "/tmp/nashi-arrays-\(UInt64.random(in: 0...UInt64.max)).plist"
    let url = URL(fileURLWithPath: place), missing = URL(fileURLWithPath: "/nonexistent/nashi-arrays.plist")
    defer { try? FileManager.default.removeItem(at: url) }
    func texts(at url: URL) -> [String]? { NSArray(contentsOf: url).map { textsOf($0 as! [Any]) } }

    let list = NSArray(array: ["s", 7, 2.5, true, ["x", "y"], ["k": "v"]] as [Any])
    check(code { try list.write(to: url) } == nil && (try? Data(contentsOf: url))?.starts(with: Array("<?xml ve".utf8)) == true, "f1_write_read: write(to:) writes XML")
    check((try? NSArray(contentsOf: url, error: ())) == list, "f1_write_read: init(contentsOf:error:) reads it")
    check(strs(["a", "b"]).write(to: url, atomically: false) && texts(at: url) == ["a", "b"], "f2_write_to_false")
    check(strs(["c"]).write(to: url, atomically: true) && texts(at: url) == ["c"], "f2_write_to_true")
    check(strs(["d"]).write(toFile: place, atomically: false) && NSArray(contentsOfFile: place) == ["d"], "f2_write_toFile_false")
    check(strs(["e"]).write(toFile: place, atomically: true) && NSArray(contentsOfFile: place) == ["e"], "f2_write_toFile_true")

    let invalid = NSArray(object: NSNull())
    check(code { try invalid.write(to: url) } == 3851 && !invalid.write(to: url, atomically: true) && !invalid.write(toFile: place, atomically: false)
          && texts(at: url) == ["e"], "f4_top_null: an array that is no property list leaves the file as it was")
    check(code { try list.write(to: missing) } == 4 && !list.write(to: missing, atomically: true) && !list.write(toFile: missing.path, atomically: false),
          "f5_unwritable")
    check(code { _ = try NSArray(contentsOf: missing, error: ()) } == 260 && NSArray(contentsOf: missing) == nil && NSArray(contentsOfFile: missing.path) == nil,
          "f6_missing")
    for (what, contents) in [("f6_hello", "hello"), ("f6_empty", ""), ("f6_dict_root", "{a = b;}")] {
        try! Data(contents.utf8).write(to: url)
        check(code { _ = try NSArray(contentsOf: url, error: ()) } == 259 && NSArray(contentsOf: url) == nil && NSArray(contentsOfFile: place) == nil
              && NSMutableArray(contentsOfFile: place) == nil, what)
    }
    try! Data("(a, b, \"c d\")".utf8).write(to: url)
    check(texts(at: url) == ["a", "b", "c d"], "f7_old_style")

    check(code { try NSArray(array: [["x"], ["k": "v"], "s"] as [Any]).write(to: url) } == nil, "an array of containers")
    for (what, read) in [("f8_mutability_nsarray", NSArray(contentsOf: url)), ("f8_mutability_mutable_contentsOf", NSMutableArray(contentsOf: url)),
                         ("f8_mutability_mutable_contentsOfFile", NSMutableArray(contentsOfFile: place))] {
        check(read != nil && isMutable(read!) && isMutable(read![0] as AnyObject) && read![1] is NSMutableDictionary && !(read![2] is NSMutableString), what)
    }
    check(NSArray().write(toFile: place, atomically: true) && NSArray(contentsOfFile: place)?.count == 0, "f9_empty_toFile_contentsOfFile")
    let grown = NSMutableArray(contentsOfFile: place)
    grown?.add("a")
    check(grown == ["a"], "a mutable array from an empty one grows")
}
fileChecks()

ATObjectiveCChecks()
print("checks: \(ATChecks())")
