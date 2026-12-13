// SPDX-License-Identifier: Apache-2.0
// The Swift half of the program Bridge: a String as an NSString and back, an Array as an
// NSArray and back, by `as`, by casts, and through Objective-C declarations. Without an
// argument it prints one line for every check that fails and, last, the number of checks
// made, which the test states. With an argument it reaches the member the argument names
// (FBReach, or a hash below) and must not come back.

import Foundation

func check(_ holds: Bool, _ what: String, line: Int32 = #line) {
    FBCheck(holds ? 1 : 0, what, "main.swift", line)
}

if CommandLine.arguments.count > 1 {
    if CommandLine.arguments[1] == "swift-array-hash" {
        _ = ([CommandLine.arguments[1]] as NSArray).hash
    }
    if CommandLine.arguments[1] == "swift-mutable-array-add" {
        NSMutableArray().add(CommandLine.arguments[1])
    }
    if CommandLine.arguments[1] == "swift-mutable-array-capacity" {
        _ = NSMutableArray(capacity: CommandLine.arguments.count)
    }
    FBReach(CommandLine.arguments[1])
}

/// A value the optimizer cannot see through, so that a string is built at run time.
@inline(never)
func opaque<T>(_ value: T) -> T {
    value
}

/// A string known to Foundation by the two primitive methods, written in Swift.
final class Letters: NSString {
    var units: [unichar] = []

    override var length: Int {
        units.count
    }

    override func character(at index: Int) -> unichar {
        units[index]
    }
}

/// An array known to Foundation by the two primitive methods, written in Swift.
final class Shelf: NSArray {
    var items: [AnyObject] = []

    override var count: Int {
        items.count
    }

    override func object(at index: Int) -> Any {
        items[index]
    }
}

final class Token: NSObject {
    let number: Int

    init(_ number: Int) {
        self.number = number
    }
}

final class Other: NSObject {}

// The texts of the checks: empty, small and ASCII, small and not ASCII, longer than a small
// string in both kinds, each as a literal and as a string built at run time.
let literals: [String] = ["", "pear", "nashi 梨 🍐", "a pear is a fruit of the genus Pyrus", "梨は日本の果物です。🍐🍐🍐 nashi"]
let texts: [String] = literals + literals.map { opaque($0) + opaque("") } + literals.map { String(Array($0)) }

// String to NSString.
do {
    var lengths = true, units = true, sums = true, kinds = true, back = true, backThroughObjectiveC = true, fromAny = true
    for text in texts {
        let bridged = text as NSString
        let expected = Array(text.utf16)
        lengths = lengths && bridged.length == expected.count && FBLength(text) == expected.count
        units = units && expected.indices.allSatisfy { bridged.character(at: $0) == expected[$0] && FBUnit(text, $0) == Int(expected[$0]) }
        sums = sums && FBUnitSum(text) == expected.reduce(0) { $0 + Int($1) }
        kinds = kinds && FBIsString(bridged) && bridged.isKind(of: NSString.self) && (text as AnyObject) is NSString && !FBIsArray(bridged)
        back = back && (bridged as String) == text && String(describing: bridged as String) == text
        backThroughObjectiveC = backThroughObjectiveC && FBSameText(text) == text && Array(FBSameText(text).utf8) == Array(text.utf8)
        let any: Any = bridged
        fromAny = fromAny && (any as? String) == text && (any as! String) == text && ((text as Any) as? NSString)?.length == expected.count
    }
    check(texts.count == 15, "the texts")
    check(lengths, "the length of a String as an NSString is its number of UTF-16 code units, in Swift and in Objective-C")
    check(units, "character(at:) of a String as an NSString is its UTF-16 code unit")
    check(sums, "getCharacters:range: reads a String as an NSString")
    check(kinds, "a String as an object is of a kind of NSString")
    check(back, "an NSString made of a String comes back equal")
    check(backThroughObjectiveC, "a String comes back equal from a function of Objective-C")
    check(fromAny, "casts from Any convert between String and NSString")

    let text = "nashi 梨 🍐"
    let bridged = text as NSString
    check(bridged.length == 10 && bridged.character(at: 6) == 0x68A8 && bridged.character(at: 8) == 0xD83C && bridged.character(at: 9) == 0xDF50, "the code units of a text with a surrogate pair")
    var buffer = [unichar](repeating: 7, count: 4)
    bridged.getCharacters(&buffer, range: NSRange(location: 6, length: 3))
    check(buffer == [0x68A8, 0x20, 0xD83C, 7], "getCharacters(_:range:) with an NSRange")
    let length: Int = bridged.length
    let unit: UInt16 = bridged.character(at: 0)
    let range: _NSRange = NSRange(location: 1, length: 2)
    check(length == 10 && unit == 0x6E && range.location == 1 && range.length == 2, "the Swift types of the declarations")
    check((bridged.copy() as? NSString) != nil && ((bridged.copy(with: nil) as AnyObject) as? String) == text, "the copy of a String as an NSString is a string")
}

// NSString A22, NSCoding Y18. The bridge shares the cluster's short class
// only for ASCII text that fits its alphabet at that length.
do {
    let short = type(of: NSString(string: "pear"))
    for (text, fits) in [("", false), ("a\0bcdef", true), ("a\0bcdefg", false),
                         ("abcdefghi", true), ("abcdefghij", false),
                         ("acdefghijkl", true), ("acdefghijklm", false), ("é", false)] {
        let string = opaque(text) as NSString
        check((type(of: string) == short) == fits && Array((string as String).utf8) == Array(text.utf8),
              "the storage and bytes of \(text.debugDescription)")
    }
}

// Equality of a String as an NSString, which the standard library answers with Foundation's help.
do {
    let units: [unichar] = [0x61, 0x68A8, 0xD83C, 0xDF50, 0x7A]
    let swift = opaque("a梨🍐z") as NSString
    check(FBEqual(swift, FBTextObject(units, 5)), "a String as an NSString equals a foreign string of the same code units")
    check(!FBEqual(swift, FBTextObject([0x61, 0x68A8, 0xD83C, 0xDF51, 0x7A], 5)) && !FBEqual(swift, FBTextObject(units, 4)), "and no foreign string of other code units")
    check(!FBEqual(swift, NSObject()) && !FBEqual(swift, nil) && !FBEqual(swift, ["a梨🍐z"] as NSArray), "and no object that is not a string")
    check(FBEqual(swift, "a梨🍐z" as NSString) && !FBEqual(swift, "a梨🍐y" as NSString) && FBEqual("pear" as NSString, opaque("pe") + "ar"), "and another String as an NSString by its text")
    let ascii = opaque("plain ascii text, longer than fifteen") as NSString
    check(FBEqual(ascii, FBTextObject(Array("plain ascii text, longer than fifteen".utf16), 37)) && !FBEqual(ascii, FBTextObject(Array("plain ascii text, longer than fifteeN".utf16), 37)), "the same for a text of ASCII alone")
}

// The hash of a String as an NSString, which the standard library asks of Foundation by the
// functions of CoreFoundation's names (StandardLibrary.m), is that of a foreign string of the
// same code units, for texts of ASCII and not, of fewer and of more than 96 units.
do {
    let long = String(repeating: "pear and nashi ", count: 8) + opaque("")
    let hashes = (texts + [long, long + "梨"]).allSatisfy { ($0 as NSString).hash == (FBTextObject(Array($0.utf16), $0.utf16.count) as! NSObject).hash }
    check(hashes && (opaque("pe") + "ar" as NSString).hash == ("pear" as NSString).hash, "the hash of a String as an NSString is NSString's")
    check(CFStringGetTypeID() != 0 && CFGetTypeID(long as NSString) == CFStringGetTypeID() && CFGetTypeID(opaque("pear") as NSString) == CFStringGetTypeID(),
          "a String as an NSString is of the type number CFStringGetTypeID answers")
}

// NSString to String.
do {
    var equal = true, views = true, native = true
    for text in texts {
        let units = Array(text.utf16)
        let foreign: String = FBMakeText(units, units.count)
        equal = equal && foreign == text && foreign.count == text.count && foreign.hashValue == text.hashValue && !(foreign < text) && !(foreign > text)
        views = views && Array(foreign.utf16) == units && Array(foreign.utf8) == Array(text.utf8) && foreign.utf8.count == text.utf8.count
            && Array(foreign.unicodeScalars) == Array(text.unicodeScalars) && foreign.utf16.count == units.count
        var grown = foreign
        grown += "!"
        native = native && grown == text + "!" && (foreign + foreign) == (text + text) && foreign.uppercased() == text.uppercased()
            && String(foreign.reversed()) == String(text.reversed())
        let object = FBTextObject(units, units.count)
        equal = equal && (object as? String) == text && (object as! NSString as String) == text && (object as? NSString)?.length == units.count
    }
    check(equal, "an NSString of Objective-C is a String equal to the text of its code units")
    check(views, "the views of a String made of a foreign NSString")
    check(native, "a String made of a foreign NSString takes part in the operations of String")

    let converted: (UnsafePointer<unichar>, Int) -> String = FBMakeText
    let optional: () -> String? = FBNoText
    check(converted([0x6F, 0x6B], 2) == "ok" && optional() == nil, "a declaration of Objective-C that names NSString is imported with String")
    check(FBNoTextAgainstItsDeclaration() == "", "nil where the declaration promises a string is the empty string")

    // A string that changes after it became a String: the String is the text at that time.
    let mutable = FBText(units: [0x6F, 0x6E, 0x65], count: 3)
    let snapshot = mutable as String
    mutable.setUnit(0x61, at: 1)
    check(snapshot == "one" && (mutable as String) == "oae", "a String made of a string that changes later keeps the text it had")

    // Code units that are no text: the String has the replacement character in their place.
    let lone = FBMakeText([0x61, 0xD83C, 0x62], 3)
    check(Array(lone.unicodeScalars) == ["a", "\u{FFFD}", "b"] && Array(lone.utf8) == [0x61, 0xEF, 0xBF, 0xBD, 0x62], "half a surrogate pair becomes U+FFFD")

    let letters = Letters()
    letters.units = Array("Swift の文字列 🍐".utf16)
    check((letters as String) == "Swift の文字列 🍐" && FBLength(letters as String) == letters.units.count && (letters as AnyObject as? String)?.utf8.count == "Swift の文字列 🍐".utf8.count, "a subclass of NSString written in Swift becomes a String")
    let copy = letters.copy() as AnyObject
    check(copy !== letters && !(copy is Letters) && (copy as? String) == "Swift の文字列 🍐", "its copy is a string of Foundation's own with the same text")
    check((NSString() as String) == "" && NSString().length == 0 && (NSString() as String).isEmpty, "NSString() is the empty string")
}

// Array to NSArray.
do {
    let words = ["pear", "梨", "🍐", opaque("a word that is longer than a small string")]
    let bridged = words as NSArray
    check(bridged.count == 4 && FBCount(words) == 4 && FBIsArray(bridged) && bridged.isKind(of: NSArray.self) && !FBIsString(bridged), "an Array as an NSArray has its count and is of a kind of NSArray")
    check((0 ..< 4).allSatisfy { (bridged.object(at: $0) as? String) == words[$0] && (FBObjectAt(words, $0) as? String) == words[$0] }, "object(at:) of an Array of String is the String as an object")
    check(FBIsString(bridged.object(at: 1)) && FBLength(bridged.object(at: 3) as! String) == words[3].utf16.count && words[3].utf16.count > 15, "the elements are strings to Objective-C")
    check(FBLengthsByIndex(words) == 4 + 1 + 2 + words[3].utf16.count && FBLengthsByEnumeration(words) == 7 + words[3].utf16.count, "Objective-C reads the Array by objectAtIndex: and by for-in")
    check((bridged as? [String]) == words && (bridged as! [String]) == words && (bridged as [AnyObject]).count == 4, "an NSArray made of an Array comes back equal")
    check((FBSameArray(words) as? [String]) == words && (bridged as? [Int]) == nil && (bridged as? [NSObject])?.count == 4, "the conditional cast checks every element")
    let any: Any = bridged
    check((any as? [String]) == words && ((words as Any) as? NSArray)?.count == 4 && (words as AnyObject) is NSArray, "casts from Any convert between Array and NSArray")

    let none: [String] = []
    check((none as NSArray).count == 0 && ((none as NSArray) as? [String]) == [] && FBCount(none) == 0 && FBLengthsByEnumeration(none) == 0, "the empty Array")

    let tokens = (0 ..< 40).map { Token($0) }
    let objects = tokens as NSArray
    check(objects.count == 40 && (0 ..< 40).allSatisfy { objects.object(at: $0) as AnyObject === tokens[$0] && FBObjectAt(tokens, $0) as AnyObject === tokens[$0] }, "an Array of objects hands out the objects themselves")
    check((objects as? [Token])?.map(\.number) == Array(0 ..< 40) && (objects as? [Other]) == nil && (objects as! [NSObject]).count == 40, "and comes back as an Array of their class and of no other")
    check((FBCopy(objects) as? [Token])?.last === tokens[39] && FBIsArray(FBCopy(objects)), "the copy of an Array as an NSArray is an array of the same objects")

    let numbers = [3, 1, 4, 1, 5]
    check((numbers as NSArray).count == 5 && ((numbers as NSArray) as? [Int]) == numbers && ((numbers as NSArray) as? [String]) == nil && ((numbers as NSArray).object(at: 2) as? Int) == 4, "an Array of values that are no objects comes back with its values")
    let nested = [["a", "b"], [], ["c"]]
    check(((nested as NSArray) as? [[String]]) == nested && ((nested as NSArray).object(at: 0) as? NSArray)?.count == 2, "an Array of Arrays is an NSArray of NSArrays")
}

// NSArray to Array.
do {
    let expected = (0 ..< 40).map { "w\($0)" }
    let words: [String] = FBMakeWords(40)
    check(words == expected && words.count == 40 && words[39] == "w39" && words.last == "w39", "an NSArray of strings of Objective-C is an Array of String")
    check(Array(words[10 ..< 13]) == ["w10", "w11", "w12"] && words.reversed().first == "w39" && words.map(\.count).reduce(0, +) == 110, "the Array takes part in the operations of Array")
    var grown = words
    grown.append("more")
    check(grown.count == 41 && grown[40] == "more" && grown[0] == "w0" && words.count == 40 && FBMakeWords(0) == [], "appending to it leaves the original alone; the empty NSArray is the empty Array")

    let typed: (Int) -> [String] = FBMakeWords
    let untyped: () -> [Any] = FBMakeMixed
    check(typed(2) == ["w0", "w1"] && untyped().count == 3, "a declaration of Objective-C that names NSArray is imported with Array")
    let mixed = FBMakeMixed()
    check((mixed[0] as? String) == "w0" && !(mixed[1] is String) && mixed[1] is NSObject && (mixed[2] as? String) == "w2", "an NSArray of several classes is an Array of Any")
    check(FBNoWordsAgainstTheirDeclaration() == [], "nil where the declaration promises an array is the empty Array")

    let object = FBWordsObject(40)
    let list = object as! NSArray
    check(list.count == 40 && (list.object(at: 7) as? String) == "w7" && (object as? [String]) == expected && (list as? [String]) == expected && (object as? [Any])?.count == 40, "casts of a foreign NSArray to Arrays")
    let objects = list as [AnyObject]
    check(objects.count == 40 && Array(objects[20 ..< 23]).map { $0 as? String } == ["w20", "w21", "w22"] && (objects + objects).count == 80 && (objects.last as? String) == "w39", "a foreign NSArray as an Array of objects: elements, a slice, a copy of the elements")
    var sum = 0
    for element in objects {
        sum += (element as? NSString)?.length ?? -1000
    }
    check(sum == 110, "iterating over a foreign NSArray")
    let mixedObject = FBMixedObject()
    check((mixedObject as? [String]) == nil && (mixedObject as? [NSObject])?.count == 3 && (mixedObject as? [Any])?.count == 3 && (mixedObject as? NSArray)?.count == 3, "the conditional cast of a foreign NSArray fails when one element is of another class")

    // An array that changes after it became an Array: the Array has the elements of that time.
    let mutable = FBWordsObject(3) as! FBList
    let snapshot = mutable as NSArray as! [String]
    let objectSnapshot = mutable as NSArray as [AnyObject]
    mutable.setItem("changed" as NSString, at: 1)
    check(snapshot == ["w0", "w1", "w2"] && (objectSnapshot[1] as? String) == "w1" && (mutable as NSArray as? [String]) == ["w0", "changed", "w2"], "an Array made of an array that changes later keeps the elements it had")

    let shelf = Shelf()
    shelf.items = ["on" as NSString, "the" as NSString, "shelf" as NSString]
    check(((shelf as NSArray) as? [String]) == ["on", "the", "shelf"] && FBCount(shelf as [AnyObject]) == 3 && FBLengthsByEnumeration(["on", "the", "shelf"]) == 10, "a subclass of NSArray written in Swift becomes an Array")
    let copy = shelf.copy() as AnyObject
    check(copy !== shelf && !(copy is Shelf) && (copy as? [String]) == ["on", "the", "shelf"] && (copy as? NSArray)?.object(at: 0) as AnyObject === shelf.items[0], "its copy is an array of Foundation's own with the same objects")
    check((NSArray() as [AnyObject]).isEmpty && NSArray().count == 0 && (NSArray() as? [String]) == [], "NSArray() is the empty array")
}

// NSMutableArray() from Swift: an empty array that is an object of its own class.
do {
    let made = NSMutableArray()
    let other = NSMutableArray()
    check(made.count == 0 && made.isKind(of: NSMutableArray.self) && made.isKind(of: NSArray.self) && (made as AnyObject) is NSArray && (made as AnyObject) is NSMutableArray
          && !((NSArray() as AnyObject) is NSMutableArray) && FBIsArray(made) && FBCount(made as NSArray as [AnyObject]) == 0, "NSMutableArray() is empty and of a kind of NSArray")
    check(made !== other && made === (made as NSArray) && made == other && made.isEqual(NSArray()) && NSArray().isEqual(made) && made == made && !made.isEqual(nil)
          && !made.isEqual(NSObject()) && made != (["a"] as NSArray) && made.hash == 0 && made.hashValue == other.hashValue, "two are two objects that are equal, with the hash of an empty array")
    let object: AnyObject = made
    check((made as NSArray as [AnyObject]).isEmpty && (made as NSArray as? [String]) == [] && (object as? [Any])?.count == 0 && (made.copy() as? NSArray)?.count == 0
          && !(made.copy() is NSMutableArray) && FBClassName(made) != FBClassName(NSArray()), "it becomes the empty Array, and its copy is no mutable array")
}

FBObjectiveCChecks()
FBManualChecks()
// Equality where Foundation answers: a foreign string or an array is the receiver.
do {
    let units: [unichar] = [0x61, 0x68A8, 0xD83C, 0xDF50, 0x7A]
    let swift = opaque("a梨🍐z") as NSString
    check(FBEqual(FBTextObject(units, 5), swift) && FBEqual(FBCopy(FBTextObject(units, 5)), swift) && FBEqual(FBTextObject(units, 5), FBTextObject(units, 5)),
          "a foreign string equals a String as an NSString of the same code units")
    check(!FBEqual(FBTextObject(units, 5), opaque("a梨🍐y") as NSString) && !FBEqual(FBTextObject(units, 4), swift) && !FBEqual(FBTextObject(units, 5), [swift] as NSArray),
          "and no String of other code units")
    let long = opaque("plain ascii text, longer than fifteen")
    check(FBEqual(FBTextObject(Array(long.utf16), 37), long as NSString) && !FBEqual(FBTextObject(Array(long.utf16), 36), long as NSString), "the same for a text of ASCII alone")
    check(NSString() == NSString() && NSString() == ("" as NSString) && NSString() != ("a" as NSString) && NSString().isEqual(opaque("")), "NSString() equals the empty string")
    let letters = Letters()
    letters.units = Array("Swift の文字列".utf16)
    check(letters == ("Swift の文字列" as NSString) && letters.isEqual(opaque("Swift の文字列")) && letters != ("Swift の文字" as NSString) && !letters.isEqual(nil),
          "a subclass of NSString written in Swift equals by its code units")

    check((["a"] as NSArray).isEqual(["a"] as NSArray) && (opaque(["a", "梨"]) as NSArray) == (["a", "梨"] as NSArray), "Arrays as NSArrays are equal by their elements")
    check(!(["a"] as NSArray).isEqual(["b"] as NSArray) && !(["a"] as NSArray).isEqual(["a", "a"] as NSArray) && !(["a"] as NSArray).isEqual("a" as NSString)
          && !(["a"] as NSArray).isEqual(nil) && ([1, 2] as NSArray) != ([1, 3] as NSArray), "and not equal when an element, the count or the kind of object differs")
    check(NSArray() == NSArray() && NSArray() == ([String]() as NSArray) && NSArray() != (["a"] as NSArray), "NSArray() equals the empty array")
    check(FBEqual(FBWordsObject(3), ["w0", "w1", "w2"] as NSArray) && FBEqual(["w0", "w1", "w2"] as NSArray, FBWordsObject(3)) && FBEqual(FBCopy(FBWordsObject(3)), FBWordsObject(3))
          && !FBEqual(FBWordsObject(3), ["w0", "w1", "w3"] as NSArray) && !FBEqual(["w0", "w1"] as NSArray, FBWordsObject(3)), "a foreign array and an Array as an NSArray compare by their elements")
    let shelf = Shelf()
    shelf.items = ["on" as NSString, Token(1)]
    let other = Shelf()
    other.items = [opaque("on") as NSString, shelf.items[1]]
    check(shelf == other && shelf.isEqual(shelf.copy()) && !shelf.isEqual([opaque("on") as NSString, Token(1)] as NSArray), "a subclass of NSArray written in Swift equals by its elements")
    check(([["a"], ["b", "c"]] as NSArray) == ([["a"], ["b", "c"]] as NSArray) && ([["a"], ["b", "c"]] as NSArray) != ([["a"], ["b", "d"]] as NSArray), "Arrays of Arrays compare their inner arrays")
}

// Format strings: the specifiers of printf, `%@` for the description of an object, `%C` for a
// UTF-16 code unit, and an argument by its position (docs/spec/Foundation/String.md).
do {
    let name = "world" as NSString
    check(String(format: "hello %@!", name) == "hello world!" && String(format: "%@", arguments: [name]) == "world", "%@ prints the description of an object")
    check(String(format: "%d|%5d|%-5d|%05d|%+d", 42, 42, 42, 42, 42) == "42|   42|42   |00042|+42", "integers with widths and flags")
    check(String(format: "%ld %lld %x %X %o %u", 5_000_000_000, -5_000_000_000 as Int64, 255, 255, 8, 7 as UInt32) == "5000000000 -5000000000 ff FF 10 7"
          && String(format: "%d", 4_294_967_298) == "2", "length modifiers and bases, and %d reads 32 bits of a 64-bit integer")
    check(String(format: "%D %d", 5, 7) == "5 7" && String(format: "%U|%O|%5D|%lD", 7 as UInt32, 8, -42, -5_000_000_000) == "7|10|  -42|-5000000000"
          && String(format: "%2$D %1$U", 3, -4) == "-4 3", "%D, %U and %O print as %d, %u and %o and take their argument")
    check(String(format: "%.2f %e %g %5.1f", 3.14159, 1500.0, 0.5, 2.25 as Float) == "3.14 1.500000e+03 0.5   2.2"
          && String(format: "%*d|%.*f", 4, 7, 1, 2.75) == "   7|2.8", "floating-point numbers, and a width and a precision from the arguments")
    check("abc".withCString { String(format: "[%s][%5s][%.2s]", $0, $0, $0) } == "[abc][  abc][ab]" && String(format: "%c%C%%", 65, 0x3042) == "A\u{3042}%",
          "C strings, an 8-bit character, a UTF-16 code unit and the percent sign")
    check(String(format: "%2$@ %1$@", "a" as NSString, "b" as NSString) == "b a" && String(format: "[%6@][%-6@]", "ab" as NSString, "cd" as NSString) == "[ab][cd]"
          && String(format: "50%") == "50", "arguments by position, no width on %@, and a specifier the format ends in")
    check(String(format: "%@", NSObject()).hasPrefix("<NSObject: 0x") && String(format: "plain \u{e9}") == "plain \u{e9}" && String(format: "") == "",
          "the description of the root class, and a format without a specifier")
    check(String(format: "%p|%p", 0, 0x1f) == "0x0|0x1f" && String(format: "[%6p][%-6p][%06p][%.3p]", 0, 0, 0, 0) == "[   0x0][0x0   ][0x0000][0x000]",
          "a null pointer prints as 0x0 in its width, as any other pointer does")
}

print("checks:", FBChecks())
