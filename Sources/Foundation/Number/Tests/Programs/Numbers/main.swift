// SPDX-License-Identifier: Apache-2.0
// The program Numbers: what the probes of Foundation/NSNumber do not observe of NSValue,
// NSNumber and the bridge of the numeric types on the Nashi target
// (docs/spec/Foundation/NSNumber.md, "Not probed" and "What Nashi declares"): the selectors of
// the Objective-C names, the type a number is stored as, the conversions and the hash at values
// the oracle did not record, the layout of type encodings, the numeric types whose bridge has no entry,
// and the choices recorded as unobserved. Without an argument it prints one line for every
// check that fails and, last, the number of checks made, which the test states. With an
// argument it reaches the call the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

func code(_ value: NSValue) -> String {
    String(cString: value.objCType)
}

/// A value of the type `encoding` names, made of zero bytes.
func zeros(_ encoding: String) -> NSValue {
    let bytes = [UInt8](repeating: 0, count: 256)
    return bytes.withUnsafeBytes { NSValue(bytes: $0.baseAddress!, objCType: encoding) }
}

/// The number of bytes a value of the type `encoding` names holds, read from its description.
func storedSize(_ encoding: String) -> Int? {
    let text = zeros(encoding).description
    guard text.hasPrefix("{length = "), let comma = text.firstIndex(of: ","), let size = Int(text[text.index(text.startIndex, offsetBy: 10)..<comma]),
          text.hasSuffix("bytes = 0x" + String(repeating: "00", count: size) + "}") else {
        return nil
    }
    return size
}

final class Box: NSObject {}

if CommandLine.arguments.count > 1 {
    let argument = CommandLine.arguments[1]
    var word: Int64 = 0x0102030405060708
    let value = NSValue(bytes: &word, objCType: "q")
    var buffer = [UInt8](repeating: 0xFF, count: 16)
    var small: Int32 = 7
    switch argument {
    case "get-value-size-smaller": value.getValue(&buffer, size: 4)
    case "get-value-size-larger": value.getValue(&buffer, size: 16)
    case "get-value-size-selector": NumbersGetValueSize(value, &buffer, 7)
    case "number-get-value-size": NSNumber(value: Int32(7)).getValue(&buffer, size: 8)
    case "pointer-of-int32": _ = NSValue(bytes: &small, objCType: "i").pointerValue
    case "object-of-range": _ = NSValue(range: NSRange(location: 1, length: 2)).nonretainedObjectValue
    case "range-of-pointer": _ = NSValue(pointer: nil).rangeValue
    case "force-cast-int": _ = NSNumber(value: 1.5) as! Int
    case "force-cast-bool": _ = NSNumber(value: 2) as! Bool
    case "force-cast-float": _ = NSNumber(value: 0.1) as! Float
    default:
        if argument.hasPrefix("encoding:") {
            _ = zeros(String(argument.dropFirst(9)))
        }
    }
    print("returned from", argument)
    exit(0)
}

// MARK: - Selectors

do {
    let big = NumbersInitWithLongLong(5_000_000_000)
    check(NumbersIntValue(big) == 705_032_704 && NumbersIntegerValue(big) == 5_000_000_000, "intValue is the C int and integerValue the NSInteger")
    check(NumbersUnsignedIntValue(big) == 705_032_704 && NumbersUnsignedIntegerValue(big) == 5_000_000_000 && NumbersLongLongValue(big) == 5_000_000_000
        && NumbersUnsignedLongLongValue(big) == 5_000_000_000, "the wide accessors by their selectors")
    let small = NumbersInitWithInteger(-300)
    check(NumbersCharValue(small) == -44 && NumbersUnsignedCharValue(small) == 212 && NumbersShortValue(small) == -300 && NumbersUnsignedShortValue(small) == 65236,
          "the narrow accessors by their selectors")
    check(NumbersFloatValue(small) == -300 && NumbersDoubleValue(small) == -300 && NumbersBoolValue(small), "floatValue, doubleValue and boolValue by their selectors")
    let made: [(Any, String, String)] = [
        (NumbersInitWithBool(true), "c", "1"), (NumbersInitWithChar(-5), "c", "-5"), (NumbersInitWithUnsignedChar(200), "s", "200"),
        (NumbersInitWithShort(-6), "s", "-6"), (NumbersInitWithUnsignedShort(65535), "i", "65535"), (NumbersInitWithInt(-7), "i", "-7"),
        (NumbersInitWithUnsignedInt(4_294_967_295), "q", "4294967295"), (NumbersInitWithInteger(-8), "q", "-8"),
        (NumbersInitWithUnsignedInteger(9), "q", "9"), (NumbersInitWithLongLong(-10), "q", "-10"),
        (NumbersInitWithUnsignedLongLong(18_446_744_073_709_551_615), "Q", "18446744073709551615"), (NumbersInitWithFloat(1.5), "f", "1.5"),
        (NumbersInitWithDouble(-2.5), "d", "-2.5"),
    ]
    for (object, type, text) in made {
        let number = object as? NSNumber
        check(number != nil && String(cString: NumbersObjCType(object)) == type && NumbersStringValue(object) == text && number?.stringValue == text,
              "the initializer of \(text) by its selector makes a number of type \(type)")
    }
    check((NumbersInitWithBool(true) as AnyObject) === NSNumber(value: true) && (NumbersInitWithBool(false) as AnyObject) === NSNumber(value: false),
          "initWithBool: answers with the two Boolean numbers")
    var seven: Int32 = 7
    let raw = NumbersInitWithBytes(&seven, "i")
    check(raw is NSValue && !(raw is NSNumber) && String(cString: NumbersObjCType(raw)) == "i", "initWithBytes:objCType: makes a value that is no number")
    var read: [Int32] = [0, -1]
    NumbersGetValue(raw, &read)
    check(read == [7, -1], "getValue: copies the stored bytes and no more")
    read = [0, -1]
    NumbersGetValueSize(raw, &read, 4)
    check(read == [7, -1], "getValue:size: copies the stored bytes and no more")
    check(NumbersIsEqualToValue(raw, NSNumber(value: Int32(7))) && !NumbersIsEqualToValue(raw, NSNumber(value: Int64(7))), "isEqualToValue: compares type and bytes")
    check(NumbersIsEqualToNumber(NSNumber(value: Int32(7)), NSNumber(value: 7.0)) && !NumbersIsEqualToNumber(NSNumber(value: Int32(7)), NSNumber(value: 7.5)),
          "isEqualToNumber: compares the values")
    check(NumbersIsEqual(raw, NSNumber(value: Int32(7))) && !NumbersIsEqual(NSNumber(value: Int32(7)), raw) && !NumbersIsEqual(raw, nil) && !NumbersIsEqual(raw, Box()),
          "isEqual: of a value compares as values, and of a number only with a number")
    check(NumbersHash(NSNumber(value: 42)) == 111_486_301_962 && Int(bitPattern: NumbersHash(raw)) == (raw as? NSValue)?.hash, "hash by its selector")
    check(NumbersDescription(raw) == "{length = 4, bytes = 0x07000000}" && NumbersDebugDescription(raw) == "{length = 4, bytes = 0x07000000}"
        && NumbersDescription(NSNumber(value: 0.5)) == "0.5" && NumbersDebugDescription(NSNumber(value: true)) == "1", "description and debugDescription by their selectors")
    check(NumbersDescriptionWithLocale(NSNumber(value: 1_234_567), NumbersLocale("de_DE")) == "1.234.567"
        && NumbersDescriptionWithLocale(NSNumber(value: 1_234_567), nil) == "1234567", "descriptionWithLocale: with a locale object and with none")
    let box = Box()
    let memory = UnsafeMutableRawPointer.allocate(byteCount: 8, alignment: 8)
    check(NumbersPointerValue(NSValue(pointer: memory)) == memory && NumbersPointerValue(NSValue(pointer: nil)) == nil, "pointerValue by its selector")
    check((NumbersNonretainedObjectValue(NSValue(nonretainedObject: box)) as AnyObject?) === box && NumbersNonretainedObjectValue(NSValue(nonretainedObject: nil)) == nil,
          "nonretainedObjectValue by its selector")
    memory.deallocate()
    let range = NumbersRangeValue(NSValue(range: NSRange(location: 3, length: 9)))
    check(range.location == 3 && range.length == 9, "rangeValue by its selector")
    check((NumbersCopy(raw) as AnyObject) === (raw as AnyObject) && (NumbersCopy(NSNumber(value: 1.5)) as? NSNumber)?.doubleValue == 1.5, "copy answers with the value itself")
    for name in ["decimalValue", "compare:", "initWithPointer:", "initWithRange:", "valueOf:"] {
        check(!NumbersResponds(NSNumber.self, name), "\(name) is no selector of a number")
    }
    for name in ["initWithBytes:objCType:", "getValue:", "getValue:size:", "objCType", "isEqualToValue:", "copyWithZone:", "integerValue", "charValue", "isEqualToNumber:"] {
        check(NumbersResponds(NSNumber.self, name), "\(name) is a selector of a number")
    }
}

// MARK: - The type a number is stored as

check(code(NSNumber(value: Float.nan)) == "d" && code(NSNumber(value: Float.infinity)) == "d" && code(NSNumber(value: -Float.infinity)) == "d",
      "a float that is not finite is stored as a double")
check(code(NSNumber(value: Float(0))) == "f" && code(NSNumber(value: Float(1))) == "f" && code(NSNumber(value: Float.leastNonzeroMagnitude)) == "f", "a finite float stays a float")
check(code(NSNumber(value: UInt(Int.max))) == "q" && code(NSNumber(value: UInt(Int.max) + 1)) == "Q" && code(NSNumber(value: UInt64(Int64.max))) == "q"
    && code(NSNumber(value: UInt64(Int64.max) + 1)) == "Q", "an unsigned integer is Q only above the largest signed one")
check(code(NSNumber(value: UInt8.max)) == "s" && code(NSNumber(value: UInt16.max)) == "i" && code(NSNumber(value: UInt32(0))) == "q", "the narrow unsigned types are the next wider signed ones")
do {
    let pointer = NSNumber(value: 5).objCType
    check(String(cString: pointer) == "q", "the encoding of a number outlives the number")
    var text: [CChar] = [0x69, 0]
    var seven: Int32 = 7
    let value = NSValue(bytes: &seven, objCType: &text)
    text[0] = 0x71
    seven = 9
    check(code(value) == "i" && value.value(of: Int32.self) == 7, "a value keeps a copy of its bytes and of its encoding")
    check(NSNumber(value: Int8(1)) !== NSNumber(value: true) && NSNumber(value: Int8(1)) !== NSNumber(value: Int8(1)), "only a Bool makes the Boolean numbers")
    check((true as NSNumber) === NSNumber(booleanLiteral: true) && (false as NSNumber) === (NSNumber(value: false).copy() as AnyObject), "the Boolean numbers through the bridge, the literal and a copy")
}

// MARK: - Conversions

do {
    func all(_ number: NSNumber) -> [String] {
        [String(number.int8Value), String(number.uint8Value), String(number.int16Value), String(number.uint16Value), String(number.int32Value),
         String(number.uint32Value), String(number.int64Value), String(number.uint64Value), String(number.intValue), String(number.uintValue)]
    }
    check(all(NSNumber(value: -3.99)) == ["-3", "253", "-3", "65533", "-3", "4294967293", "-3", "18446744073709551615", "-3", "18446744073709551615"],
          "the integers of -3.99: the narrow ones are the low bits of the signed 64-bit one")
    check(all(NSNumber(value: Float(-3.5))) == all(NSNumber(value: -3.5)), "a float converts as the double of its value")
    check(all(NSNumber(value: 9_223_372_036_854_775_808.0)) == ["-1", "255", "-1", "65535", "-1", "4294967295", "9223372036854775807", "9223372036854775808",
                                                                 "9223372036854775807", "9223372036854775808"], "the integers of 2^63 as a double")
    check(all(NSNumber(value: -9_223_372_036_854_775_808.0)) == ["0", "0", "0", "0", "0", "0", "-9223372036854775808", "9223372036854775808", "-9223372036854775808",
                                                                  "9223372036854775808"], "the integers of -2^63 as a double")
    check(NSNumber(value: 18_446_744_073_709_551_616.0).uint64Value == 0 && NSNumber(value: 1.5e19).uint64Value == 15_000_000_000_000_000_000
        && NSNumber(value: -0.5).uint64Value == .max && NSNumber(value: 0.5).uint64Value == 0, "the unsigned 64-bit integer of a double is the low word of its 128-bit integer")
    check(NSNumber(value: -5.0).uint64Value == .max - 4 && NSNumber(value: Float(-1000)).uintValue == .max - 999 && NSNumber(value: -1.0).uint64Value == .max
        && NSNumber(value: -9_007_199_254_740_991.0).uint64Value == 18_437_736_874_454_810_625 && NSNumber(value: -5.5).uint64Value == .max
        && NSNumber(value: -9_007_199_254_740_994.0).uint64Value == 18_437_736_874_454_810_622
        && NSNumber(value: -18_014_398_509_481_988.0).uint64Value == 18_428_729_675_200_069_628
        && NSNumber(value: -36_028_797_018_963_964.0).uint64Value == 18_410_715_276_690_587_652
        && NSNumber(value: 7.0).uint64Value == 7, "a double without a fraction of a magnitude below 2^55 is read as that integer")
    check(NSNumber(value: -36_028_797_018_963_976.0).uint64Value == 18_410_715_276_690_587_648
        && NSNumber(value: -36_028_797_018_963_968.0).uint64Value == 18_410_715_276_690_587_648
        && NSNumber(value: -4_611_686_018_427_388_928.0).uintValue == 13_835_058_055_282_163_712
        && NSNumber(value: 9_223_372_036_854_774_784.0).uint64Value == 9_223_372_036_854_774_784,
          "a negative double of a magnitude from 2^55 is the low word of its 128-bit integer")
    check(NSNumber(value: 1e39).uint64Value == .max && NSNumber(value: -1e39).uint64Value == 0 && NSNumber(value: 18_446_744_073_710_600_192.0).uint64Value == 1_048_576,
          "the 128-bit integer of a double is kept within its type")
    check(all(NSNumber(value: UInt64.max - 1)) == ["-2", "254", "-2", "65534", "-2", "4294967294", "-2", "18446744073709551614", "-2", "18446744073709551614"],
          "the integers of an unsigned integer above the signed ones")
    check(NSNumber(value: UInt64.max).floatValue == 1.8446744e19 && NSNumber(value: Int64(16_777_217)).floatValue == 16_777_216
        && NSNumber(value: Float(0.1)).floatValue == 0.1 && NSNumber(value: -1e300).floatValue == -.infinity, "floatValue of each kind")
    check(NSNumber(value: UInt64.max).boolValue && !NSNumber(value: Float(-0.0)).boolValue && NSNumber(value: Float.leastNonzeroMagnitude).boolValue, "boolValue looks at the whole value")
    check(NSNumber(value: Float(1e20)).decimalValue.description == "100000000000000000000" && NSNumber(value: -2.5).decimalValue.description == "-2.5"
        && NSNumber(value: Float.nan).decimalValue.isNaN && NSNumber(value: -Double.infinity).decimalValue.isNaN
        && NSNumber(value: Int8(-128)).decimalValue == Decimal(-128), "decimalValue of each kind")
    check(NSNumber(value: Double(sign: .minus, exponent: 0, significand: .nan)).stringValue == "nan" && NSNumber(value: -Float.infinity).stringValue == "-inf"
        && NSNumber(value: Float(-0.0)).stringValue == "-0" && NSNumber(value: Float(1e-5)).stringValue == "1e-05", "stringValue of floating-point edges")
}

// MARK: - Comparison, equality and hash

do {
    func both(_ left: NSNumber, _ right: NSNumber) -> [ComparisonResult] {
        [left.compare(right), right.compare(left)]
    }
    let nan = NSNumber(value: Double.nan)
    check(both(nan, NSNumber(value: -1.0)) == [.orderedAscending, .orderedDescending] && both(nan, NSNumber(value: -Double.infinity)) == [.orderedAscending, .orderedDescending]
        && both(nan, NSNumber(value: -5)) == [.orderedAscending, .orderedDescending] && both(nan, NSNumber(value: Float.nan)) == [.orderedSame, .orderedSame],
          "a value that is not a number is below every number and equal to another such value")
    check(both(NSNumber(value: UInt64.max), NSNumber(value: UInt64.max - 1)) == [.orderedDescending, .orderedAscending]
        && both(NSNumber(value: UInt64.max), NSNumber(value: Int64.max)) == [.orderedDescending, .orderedAscending]
        && both(NSNumber(value: UInt64(1) << 63), NSNumber(value: UInt64(1) << 63)) == [.orderedSame, .orderedSame], "integers above the signed ones compare exactly")
    check(both(NSNumber(value: Int64.max), NSNumber(value: Int64.max - 1)) == [.orderedDescending, .orderedAscending]
        && both(NSNumber(value: Int64.max - 1), NSNumber(value: 9_223_372_036_854_775_807.0)) == [.orderedSame, .orderedSame],
          "two integers compare exactly, and an integer against a double as doubles")
    check(both(NSNumber(value: Float(1.5)), NSNumber(value: Int8(2))) == [.orderedAscending, .orderedDescending], "a float against a narrow integer")
    check(NSNumber(value: Int32.min).hash == 5_700_357_391_413_936_128 && NSNumber(value: Int8(-7)).hash == 18_581_050_327 && NSNumber(value: Int16(0)).hash == 0,
          "the hash of a narrow integer is its magnitude times the factor")
    check(NSNumber(value: 0.75).hash == -4_611_686_015_772_952_143 && NSNumber(value: -0.25).hash == 4_611_686_018_427_387_904
        && NSNumber(value: 2.5).hash == -9_223_372_028_891_468_525 && NSNumber(value: -2.5).hash == -9_223_372_028_891_468_525, "the hash of a fraction")
    check(NSNumber(value: Int64(9_007_199_254_740_993)).hash == 3_900_117_277_302_849_536 && NSNumber(value: 9_007_199_254_740_992.0).hash == 3_900_117_277_302_849_536
        && NSNumber(value: 1e300).hash == 0 && NSNumber(value: Double.infinity).hash == 0 && NSNumber(value: -Double.infinity).hash == 0
        && NSNumber(value: UInt64.max).hash == 0, "the hash of a wide integer is that of its double")
    check(NSNumber(value: Float(0.5)).hash == NSNumber(value: 0.5).hash && NSNumber(value: Int8(3)).hash == NSNumber(value: 3.0).hash
        && NSNumber(value: UInt64(3)).hash == NSNumber(value: Float(3)).hash, "numbers that are equal have one hash, whatever their types")
    var seven: Int32 = 7
    var eight: Int32 = 8
    var unsigned: UInt32 = 7
    let value = NSValue(bytes: &seven, objCType: "i")
    check(value.hash == NSValue(bytes: &seven, objCType: "i").hash && value.hash != NSValue(bytes: &eight, objCType: "i").hash
        && value.hash == NSValue(bytes: &unsigned, objCType: "I").hash && value.hash != NSNumber(value: Int32(7)).hash, "the hash of a value is made of its bytes")
    check(!value.isEqual(to: NSValue(bytes: &unsigned, objCType: "I")) && value.isEqual(NSNumber(value: Int32(7)) as Any) && !value.isEqual(Box()) && !value.isEqual(nil)
        && value == NSValue(bytes: &seven, objCType: "i") && value != NSValue(bytes: &eight, objCType: "i"), "equality of values")
    check(Set([NSNumber(value: 1), NSNumber(value: 1.0), NSNumber(value: Float(1)), NSNumber(value: true), NSNumber(value: UInt8(1))]).count == 1, "equal numbers are one member of a set")
}

// MARK: - Type encodings

do {
    let sizes: [(String, Int)] = [
        ("c", 1), ("C", 1), ("B", 1), ("s", 2), ("S", 2), ("i", 4), ("I", 4), ("l", 4), ("L", 4), ("f", 4), ("q", 8), ("Q", 8), ("d", 8),
        ("*", 8), ("@", 8), ("#", 8), (":", 8), ("^v", 8), ("^^v", 8), ("^?", 8), ("@?", 8), ("^{Opaque}", 8), ("^{P=ii}", 8), ("^(U)", 8), ("r^v", 8), ("@\"NSString\"", 8),
        ("[4i]", 16), ("[0q]", 0), ("[3{P=cs}]", 12), ("{E=}", 0), ("{P=ii}", 8), ("{Q=id}", 16), ("{S=c{T=sq}d}", 32), ("{T=qc}", 16), ("{P=\"a\"i\"b\"s}", 8),
        ("(U=cq)", 8), ("(U=c[3s])", 6), ("{W=c^vc}", 24), ("{A=[2c]i}", 8),
    ]
    for (encoding, size) in sizes {
        check(storedSize(encoding) == size, "a value of the type \(encoding) holds \(size) bytes, not \(storedSize(encoding).map(String.init) ?? "an unreadable number")")
    }
    struct Pair { var a: Int64; var b: Int64 }
    var pair = Pair(a: 3, b: -4)
    let value = NSValue(bytes: &pair, objCType: "{P=qq}")
    check(value.value(of: Pair.self)?.b == -4 && value.value(of: (Int64, Int64).self)?.0 == 3 && value.value(of: String.self) == nil && value.value(of: Int64.self) == nil
        && value.value(of: [Int].self) == nil, "value(of:) answers for a plain type of the stored size alone")
    check(NSNumber(value: true).value(of: Int8.self) == 1 && NSNumber(value: UInt8(200)).value(of: Int16.self) == 200 && NSNumber(value: UInt8(200)).value(of: UInt8.self) == nil,
          "value(of:) on a number reads the type it is stored as")
    check(value.description == "{length = 16, bytes = 0x0300000000000000fcffffffffffffff}" && NSValue(range: NSRange(location: 0, length: 0)).description == "NSRange: {0, 0}"
        && "\(value)" == value.description && value.debugDescription == value.description && String(format: "%@", value) == value.description, "the descriptions of a value")
    var range = NSRange(location: 4, length: 10)
    check(NSValue(bytes: &range, objCType: "{_NSRange=QQ}").description == "NSRange: {4, 10}" && NSValue(bytes: &range, objCType: "{R=QQ}").description
        == "{length = 16, bytes = 0x04000000000000000a00000000000000}", "a value is described as a range by its encoding")
    check(NSValue(bytes: &range, objCType: "{R=QQ}").rangeValue.length == 10 && NSNumber(value: 5).pointerValue == UnsafeMutableRawPointer(bitPattern: 5),
          "rangeValue and pointerValue read an item of their size")
}

// MARK: - description(withLocale:)

do {
    let english = Locale(identifier: "en_US")
    let arabic = Locale(identifier: "ar_EG")
    check(NSNumber(value: Int8(5)).description(withLocale: arabic) == "\u{665}" && NSNumber(value: true).description(withLocale: arabic) == "1"
        && NSNumber(value: false).description(withLocale: english) == "0", "an integer is written in the locale's digits, a Boolean number is not")
    check(NSNumber(value: UInt64.max).description(withLocale: english) == "18,446,744,073,709,551,615" && NSNumber(value: Int64.min).description(withLocale: english)
        == "-9,223,372,036,854,775,808", "the widest integers with a locale")
    check(NSNumber(value: Float(1234.5)).description(withLocale: english) == "1,234.5" && NSNumber(value: 0.1 + 0.2).description(withLocale: english) == "0.3"
        && NSNumber(value: 1.0 / 3.0).description(withLocale: Locale(identifier: "de_DE")) == "0,3333333333333333" && NSNumber(value: -0.0).description(withLocale: english) == "-0"
        && NSNumber(value: 1e15).description(withLocale: english) == "1,000,000,000,000,000", "a floating-point value keeps the digits of stringValue")
    for (value, digits) in [(3.2956212316547955, "3.295621231654795"), (1.2613670881738115, "1.261367088173811"), (7.4007259272575165, "7.400725927257517"),
                            (-1234.5678901234566, "-1,234.567890123457")] {
        let number = NSNumber(value: value)
        check(number.description(withLocale: english) == digits && number.stringValue == String(digits.filter { $0 != "," }),
              "a double of 17 significant digits keeps the digits of stringValue: \(number.description(withLocale: english)) beside \(number.stringValue)")
    }
    check(NSNumber(value: Float(0.123456789)).description(withLocale: english) == "0.1234568" && NSNumber(value: 0.0001234567890123456).description(withLocale: english)
        == "0.0001234567890123456" && NSNumber(value: -0.5).description(withLocale: Locale(identifier: "de_DE")) == "-0,5"
        && NSNumber(value: Float(-0.0)).description(withLocale: english) == "-0", "the digits of stringValue at the longest fraction and at zero")
    check(NSNumber(value: 1e20).description(withLocale: english) == "1e+20" && NSNumber(value: Double.nan).description(withLocale: english) == "nan"
        && NSNumber(value: -Double.infinity).description(withLocale: arabic) == "-inf" && NSNumber(value: Float(1e-5)).description(withLocale: english) == "1e-05",
          "a value printed with an exponent or not finite stays as stringValue has it")
    check(NSNumber(value: 1234.5).description(withLocale: "fr_FR") == "1234.5" && NSNumber(value: 1234).description(withLocale: Box()) == "1234"
        && NSNumber(value: 1234).description(withLocale: NSLocale(localeIdentifier: "en_US")) == "1,234", "only a locale changes the description")
    let comma: [String: Any] = ["NSDecimalSeparator": ","]
    check(NSNumber(value: 1234.5).description(withLocale: comma) == "1234,5" && NSNumber(value: 1234567).description(withLocale: comma) == "1234567"
        && NSNumber(value: true).description(withLocale: comma) == "1" && NSNumber(value: 1234.5).description(withLocale: ["NSThousandsSeparator": "."]) == "1234.5",
          "a dictionary's decimal separator replaces the point and changes nothing else")
}

// MARK: - The bridge

do {
    func round<T: Equatable>(_ value: T, _ type: String, _ back: (NSNumber) -> T?) -> Bool {
        guard let number = (value as Any) as? NSNumber, let object = (value as AnyObject) as? NSNumber else {
            return false
        }
        return code(number) == type && code(object) == type && back(number) == value && (number as Any) as? T == value
    }
    check(round(Int8(-5), "c") { $0 as? Int8 } && round(UInt8(200), "s") { $0 as? UInt8 } && round(Int16(-300), "s") { $0 as? Int16 }
        && round(UInt16(65535), "i") { $0 as? UInt16 } && round(Int32.min, "i") { $0 as? Int32 } && round(UInt32.max, "q") { $0 as? UInt32 }
        && round(Int64.min, "q") { $0 as? Int64 } && round(UInt64.max, "Q") { $0 as? UInt64 } && round(Int.max, "q") { $0 as? Int }
        && round(UInt.max, "Q") { $0 as? UInt } && round(Float(1.5), "f") { $0 as? Float } && round(-2.5, "d") { $0 as? Double } && round(false, "c") { $0 as? Bool },
          "every numeric type becomes the number of its initializer and comes back")
    let wide = NSNumber(value: 300)
    check(wide as? Int8 == nil && wide as? UInt8 == nil && wide as? Int16 == 300 && wide as? UInt16 == 300 && wide as? Float == 300 && wide as? Bool == nil
        && !(wide is Int8) && wide is Int32, "a number is a value of the types that hold it")
    let negative = NSNumber(value: -1)
    check(negative as? UInt8 == nil && negative as? UInt16 == nil && negative as? UInt32 == nil && negative as? UInt64 == nil && negative as? UInt == nil
        && negative as? Int8 == -1 && negative as? Int64 == -1, "a negative number is no unsigned value")
    check(NSNumber(value: UInt64.max) as? Int64 == nil && NSNumber(value: UInt64.max) as? UInt == .max && NSNumber(value: 5_000_000_000) as? Int32 == nil
        && NSNumber(value: 5_000_000_000) as? UInt32 == nil && NSNumber(value: 2.0) as? UInt8 == 2 && NSNumber(value: 2.5) as? Int64 == nil, "the wide values")
    check(NSNumber(value: 0.1) as? Float == nil && NSNumber(value: 0.5) as? Float == 0.5 && NSNumber(value: 16_777_217) as? Float == nil
        && NSNumber(value: 16_777_216) as? Float == 16_777_216 && NSNumber(value: UInt64.max) as? Float == nil && NSNumber(value: UInt64(1) << 63) as? Float == 9.223372e18
        && (NSNumber(value: Double.nan) as? Float)?.isNaN == true && NSNumber(value: Double.infinity) as? Float == .infinity && NSNumber(value: 1e300) as? Float == nil,
          "a number is a float when the float holds its value, or when it is not a number")
    check(Int._unconditionallyBridgeFromObjectiveC(nil) == 0 && Int._unconditionallyBridgeFromObjectiveC(NSNumber(value: 1.5)) == 0
        && Int._unconditionallyBridgeFromObjectiveC(NSNumber(value: 7.0)) == 7 && Bool._unconditionallyBridgeFromObjectiveC(NSNumber(value: 2)) == false
        && Bool._unconditionallyBridgeFromObjectiveC(NSNumber(value: 1)) == true && Double._unconditionallyBridgeFromObjectiveC(nil) == 0
        && UInt8._unconditionallyBridgeFromObjectiveC(NSNumber(value: 256)) == 0 && Float._unconditionallyBridgeFromObjectiveC(NSNumber(value: 0.1)) == 0,
          "where Objective-C answers against its declaration the value is zero or false")
    check(AnyHashable(NSNumber(value: UInt64.max)) == AnyHashable(UInt64.max) && AnyHashable(NSNumber(value: false)) == AnyHashable(false)
        && AnyHashable(NSNumber(value: false)) != AnyHashable(0) && AnyHashable(NSNumber(value: Int8(0))) == AnyHashable(0)
        && AnyHashable(NSNumber(value: Float(1.5))) == AnyHashable(1.5) && AnyHashable(NSNumber(value: 1e30)) == AnyHashable(1e30)
        && AnyHashable(NSNumber(value: 2.0)) == AnyHashable(UInt8(2)), "a number inside AnyHashable is the Swift value it stands for")
    let values: [AnyHashable: String] = [AnyHashable(Int8(3)): "three", AnyHashable(2.5): "half"]
    check(values[AnyHashable(NSNumber(value: 3.0))] == "three" && values[AnyHashable(NSNumber(value: Float(2.5)))] == "half", "a number finds the key of its Swift value")
    let literal: NSNumber = 7
    let fraction: NSNumber = 7.5
    let truth: NSNumber = false
    check(code(literal) == "q" && code(fraction) == "d" && truth === NSNumber(value: false) && Int(exactly: fraction) == nil && Int(exactly: literal) == 7
        && Double(exactly: NSNumber(value: Int64.max)) == nil && Bool(exactly: fraction) == nil && Bool(exactly: NSNumber(value: Float(1))) == true, "literals and the exact initializers")
    var word: Int32 = 1
    let plain = NSValue(bytes: &word, objCType: "i")
    check(fraction.conforms(to: NSCoding.self) && fraction.conforms(to: NSSecureCoding.self) && plain.conforms(to: NSCoding.self) && plain.conforms(to: NSSecureCoding.self)
        && NSNumber.conforms(to: NSSecureCoding.self) && protocol_conformsToProtocol(NSSecureCoding.self, NSCoding.self) && !NSObject.conforms(to: NSCoding.self),
          "the runtime knows the two coding protocols and which classes conform")
}

print("checks:", checks)
