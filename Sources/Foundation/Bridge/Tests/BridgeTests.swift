// SPDX-License-Identifier: Apache-2.0

// Tests of the bridge between Swift and Foundation (Sources/Foundation/Bridge): NSString and
// NSArray as far as the bridge needs them, and the conversions of String and Array in both
// directions. The modules are built for the Nashi target by Sources/ObjCRuntime/build-frameworks
// with the compilers toolchain/build kept, once for the run (FrameworkBuild.swift); every test
// compiles against that build with the flags it states, runs what it compiled, and holds it to
// what it must print. A machine without Nashi's toolchain fails these tests: nothing is skipped.
//
// The program is below Tests/Programs. It prints one line for each of its checks that fails
// and, last, `checks: <n>`; the number is stated here, so a check that is no longer made fails
// the test as one that fails does.

import Foundation
import XCTest

private let bridgePrograms = repository.appendingPathComponent("Sources/Foundation/Bridge/Tests/Programs")

final class BridgeTests: XCTestCase {
    /// String and Array as NSString and NSArray and back, from Swift and from Objective-C with
    /// and without automatic reference counting, and the format initializers of String (the
    /// last nine checks).
    func testStringsAndArraysCrossInBothDirections() throws {
        try expectChecks(158, of: try FrameworkBuild.made().program("Bridge", in: bridgePrograms))
    }

    /// Where the documentation states an exception, and where the implementation covers only
    /// what the standard library asks for, the member is unimplemented and says so.
    func testWhatNeedsAnExceptionOrMoreOfFoundationIsUnimplemented() throws {
        let program = try FrameworkBuild.made().program("Bridge", in: bridgePrograms)
        let bytes = "NSString.getBytes(_:maxLength:usedLength:encoding:options:range:remaining:)"
        let compare = "NSString.compare(_:options:range:locale:)"
        for (argument, api) in [("string-index", "NSString.character(at:)"), ("empty-string-index", "NSString.character(at:)"),
                                ("string-range", "NSString.getCharacters(_:range:)"), ("string-range-location", "NSString.getCharacters(_:range:)"),
                                ("string-range-wrapping", "NSString.getCharacters(_:range:)"), ("string-range-abstract", "NSString.getCharacters(_:range:)"),
                                ("string-range-abstract-wrapping", "NSString.getCharacters(_:range:)"),
                                ("string-bare-length", "NSString.length"), ("string-bare-character", "NSString.character(at:)"),
                                ("string-encoding", bytes), ("string-options", bytes), ("string-bytes-range", bytes),
                                ("string-compare-options", compare), ("string-compare-locale", compare), ("string-compare-range", compare),
                                ("array-index", "NSArray.object(at:)"), ("empty-array-index", "NSArray.object(at:)"),
                                ("array-bare-count", "NSArray.count"), ("array-bare-object", "NSArray.object(at:)"),
                                ("array-range", "NSArray.getObjects:range:"), ("array-range-abstract", "NSArray.getObjects:range:"),
                                ("array-range-wrapping", "NSArray.getObjects:range:"),
                                ("mutable-array-index", "NSArray.object(at:)"), ("mutable-array-bare-count", "NSArray.count"), ("mutable-array-bare-hash", "NSArray.count"),
                                ("mutable-array-subclass-add", "NSMutableArray.add(_:)"), ("mutable-array-remove", "NSMutableArray.removeObject(at:)"),
                                ("mutable-array-replace", "NSMutableArray.replaceObject(at:with:)"),
                                ("array-type-id", "CFGetTypeID"), ("object-type-id", "CFGetTypeID")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"], seconds: 120)
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    /// The members of NSArray and NSMutableArray that Sources/Foundation/Array implements come
    /// back: the hash of an array, of its copy and of one bridged from Swift, the capacity,
    /// adding, inserting, and removing the last object of an empty array (ArrayTests.swift
    /// holds their values).
    func testTheImplementedArrayMembersComeBack() throws {
        let program = try FrameworkBuild.made().program("Bridge", in: bridgePrograms)
        for argument in ["array-hash", "array-copy-hash", "swift-array-hash", "mutable-array-capacity", "mutable-array-capacity-zero", "swift-mutable-array-capacity",
                         "mutable-array-add", "swift-mutable-array-add", "mutable-array-insert", "mutable-array-remove-last"] {
            let ended = try execute([program.path, argument], seconds: 120)
            XCTAssertEqual(ended.output, "returned from \(argument)\n", argument)
            XCTAssertEqual(ended.errors, "", argument)
            XCTAssertTrue(ended.status == 0 && !ended.signalled, "\(argument): status \(ended.status)")
        }
    }

    /// The declarations have the Swift types the documentation states for them, and String and
    /// Array are bridged to the two classes.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try FrameworkBuild.made()
        let preamble = "import Foundation\nfunc same<T>(_ declared: T.Type, _ documented: T.Type) {}\n"
        let right = try frameworks.typeCheck(preamble + """
            same(unichar.self, UInt16.self)
            same(NSRange.self, _NSRange.self)
            let range = NSRange(location: 1, length: 2)
            same(type(of: range.location), Int.self)
            same(type(of: range.length), Int.self)
            same(type(of: NSString().length), Int.self)
            same(type(of: NSString.character(at:)), ((NSString) -> (Int) -> unichar).self)
            same(type(of: NSString.getCharacters(_:range:)), ((NSString) -> (UnsafeMutablePointer<unichar>, NSRange) -> Void).self)
            same(type(of: NSArray().count), Int.self)
            same(type(of: NSArray.object(at:)), ((NSArray) -> (Int) -> Any).self)
            let state = NSFastEnumerationState()
            same(type(of: state.state), UInt.self)
            same(type(of: state.itemsPtr), AutoreleasingUnsafeMutablePointer<AnyObject?>?.self)
            same(type(of: state.mutationsPtr), UnsafeMutablePointer<UInt>?.self)
            same(type(of: state.extra), (UInt, UInt, UInt, UInt, UInt).self)
            same(type(of: NSArray.countByEnumerating(with:objects:count:)),
                 ((NSArray) -> (UnsafeMutablePointer<NSFastEnumerationState>, AutoreleasingUnsafeMutablePointer<AnyObject?>, Int) -> Int).self)
            _ = NSMutableArray()
            same(type(of: NSMutableArray().count), Int.self)
            same(type(of: NSMutableArray.init as () -> NSMutableArray), (() -> NSMutableArray).self)
            same(type(of: NSMutableArray.init(capacity:)), ((Int) -> NSMutableArray).self)
            same(type(of: NSMutableArray.add(_:)), ((NSMutableArray) -> (Any) -> Void).self)
            same(type(of: NSMutableArray.insert(_:at:)), ((NSMutableArray) -> (Any, Int) -> Void).self)
            same(type(of: NSMutableArray.removeLastObject), ((NSMutableArray) -> () -> Void).self)
            same(type(of: NSMutableArray.removeObject(at:)), ((NSMutableArray) -> (Int) -> Void).self)
            same(type(of: NSMutableArray.replaceObject(at:with:)), ((NSMutableArray) -> (Int, Any) -> Void).self)
            same(type(of: NSMutableArray.object(at:)), ((NSMutableArray) -> (Int) -> Any).self)
            let mutable: NSArray & NSCopying & NSFastEnumeration = NSMutableArray()
            let emptied: [AnyObject] = NSMutableArray() as NSArray as [AnyObject]
            _ = (mutable, emptied)
            let string: any NSCopying & NSObjectProtocol = NSString()
            let array: any NSCopying & NSFastEnumeration & NSObjectProtocol = NSArray()
            func bridged<T: _ObjectiveCBridgeable, C>(_: T.Type, to: C.Type) where T._ObjectiveCType == C {}
            bridged(String.self, to: NSString.self)
            bridged([Int].self, to: NSArray.self)
            let text: NSString = "text" as NSString
            let words: NSArray = ["a", "b"] as NSArray
            let back: (String, [Any]) = (text as String, words as [AnyObject])
            _ = (string, array, back)

            """, name: "bridge-types")
        XCTAssertEqual(right.status, 0, right.everything)
        XCTAssertEqual(right.everything, "")
        for (name, wrong, said) in [("index", "same(type(of: NSString.character(at:)), ((NSString) -> (UInt) -> unichar).self)", "cannot convert value of type"),
                                    ("unichar", "same(unichar.self, Int16.self)", "cannot convert value of type"),
                                    ("element", "same(type(of: NSArray.object(at:)), ((NSArray) -> (Int) -> AnyObject).self)", "cannot convert value of type"),
                                    ("location", "same(type(of: NSRange(location: 1, length: 2).location), UInt.self)", "cannot convert value of type"),
                                    ("items", "same(type(of: NSFastEnumerationState().itemsPtr), UnsafeMutablePointer<AnyObject?>?.self)", "cannot convert value of type"),
                                    ("implicit-string", "let text: String = NSString()", "'NSString' is not implicitly convertible to 'String'"),
                                    ("implicit-array", "let list: [Any] = NSArray()", "'NSArray' is not convertible to '[Any]'"),
                                    ("bridged-class", "func bridged<T: _ObjectiveCBridgeable>(_: T.Type) where T._ObjectiveCType == NSString {}\nbridged([Int].self)", "error:"),
                                    ("mutable-index", "same(type(of: NSMutableArray.removeObject(at:)), ((NSMutableArray) -> (UInt) -> Void).self)", "cannot convert value of type"),
                                    ("mutable-element", "same(type(of: NSMutableArray.add(_:)), ((NSMutableArray) -> (AnyObject) -> Void).self)", "cannot convert value of type"),
                                    ("mutable-capacity", "let made: NSMutableArray? = nil\nsame(type(of: NSMutableArray(capacity: 1)), type(of: made))", "value of optional type 'NSMutableArray?' must be unwrapped"),
                                    ("implicit-mutable-array", "let list: [Any] = NSMutableArray()", "error:"),
                                    ("mutable-from-array", "let list: NSMutableArray = NSArray()", "cannot convert value of type"),
                                    ("mutable-bridged", "func bridged<T: _ObjectiveCBridgeable>(_: T.Type) where T._ObjectiveCType == NSMutableArray {}\nbridged([Int].self)", "error:"),
                                    // A class that exists only as a superclass for the standard library is not declared.
                                    ("set", "_ = NSSet()", "cannot find 'NSSet' in scope")] {
            let ended = try frameworks.typeCheck(preamble + wrong + "\n", name: "bridge-wrong-" + name)
            XCTAssertEqual(ended.status, 1, "\(wrong)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains(said), "\(wrong)\n\(ended.errors)")
        }
    }

    /// Objective-C sees the classes with their protocols: `for ... in` over an NSArray, the
    /// element type of a parameterized NSArray, with and without automatic reference counting.
    func testObjectiveCClientsOfTheHeaders() throws {
        let frameworks = try FrameworkBuild.made()
        let include = "#import <Foundation/Foundation.h>\n"
        let uses = include + """
            NSUInteger f(NSArray<NSString *> *words, NSArray *anything, NSString *text) {
                NSUInteger sum = [words objectAtIndex:0].length + words.count + anything.count + [text characterAtIndex:0];
                for (NSString *word in words) {
                    sum += word.length;
                }
                for (id object in anything) {
                    sum += object != nil;
                }
                NSArray<NSObject *> *wider = words;
                NSMutableArray<NSString *> *made = [[NSMutableArray alloc] init];
                NSArray<NSString *> *read = made;
                sum += [NSMutableArray class] != [NSArray class];
                sum += made.count + [read objectAtIndex:0].length + [made objectAtIndex:0].length + [[NSMutableArray<NSString *> new] count];
                for (NSString *word in made) {
                    sum += word.length;
                }
                id<NSCopying, NSFastEnumeration> mutable = made;
                sum += mutable != nil;
                id<NSCopying, NSFastEnumeration> array = anything;
                id<NSCopying> string = text;
                unichar unit = 0;
                [text getCharacters:&unit range:(NSRange){ .location = 0, .length = 1 }];
                NSFastEnumerationState state = { .state = 0, .itemsPtr = 0, .mutationsPtr = 0, .extra = { 0, 0, 0, 0, 0 } };
                return sum + wider.count + (array != nil) + (string != nil) + unit + state.state + sizeof(unichar) + sizeof(NSRange);
            }
            _Static_assert(sizeof(unichar) == 2 && sizeof(NSRange) == 2 * sizeof(NSUInteger), "the sizes");
            _Static_assert(sizeof(NSFastEnumerationState) == 8 * sizeof(unsigned long), "the fields of the enumeration state");

            """
        for counted in [false, true] {
            let mode = counted ? "counted" : "manual"
            let accepted = try frameworks.checkObjectiveC(uses, name: "bridge-headers-\(mode)", counted: counted)
            XCTAssertEqual(accepted.status, 0, "\(mode): \(accepted.everything)")
            XCTAssertEqual(accepted.everything, "", mode)
            for (name, wrong, said) in [("element", "NSUInteger f(NSArray<NSString *> *words) { return [words objectAtIndex:0].count; }", "error:"),
                                        ("narrower", "void f(NSArray<NSObject *> *objects) { NSArray<NSString *> *words = objects; (void)words; }", "incompatible pointer types"),
                                        ("not-enumerable", "void f(NSString *text) { for (id unit in text) { (void)unit; } }", "error:"),
                                        ("mutable-element", "void f(NSMutableArray<NSString *> *words, NSObject *object) { [words addObject:object]; }", "incompatible pointer types"),
                                        ("mutable-narrower", "void f(NSArray *array) { NSMutableArray *made = array; (void)made; }", "incompatible pointer types"),
                                        ("mutable-nil", "void f(NSMutableArray *array) { [array addObject:nil]; }", "error:"),
                                        ("dictionary-narrower", "void f(NSDictionary *dictionary) { NSMutableDictionary *made = dictionary; (void)made; }", "incompatible pointer types"),
                                        ("dictionary-key", "void f(NSDictionary<NSString *, NSArray *> *d, NSString *key) { NSString *value = [d objectForKey:key]; (void)value; }", "incompatible pointer types"),
                                        ("undeclared-set", "void f(void) { (void)[NSSet class]; }", "error:")] {
                let ended = try frameworks.checkObjectiveC(include + wrong + "\n", name: "bridge-headers-\(name)-\(mode)", counted: counted)
                XCTAssertEqual(ended.status, 1, "\(wrong)\n\(ended.everything)")
                XCTAssertTrue(ended.errors.contains(said), "\(wrong)\n\(ended.errors)")
            }
        }
    }

    /// Acceptance test 3 of toolchain/acceptance passes with the modules, beside tests 1 and 2:
    /// String to the NSString equivalent and back, Array to the NSArray equivalent and back.
    func testAcceptanceTestThreePasses() throws {
        let frameworks = try FrameworkBuild.made()
        var command = [repository.appendingPathComponent("toolchain/acceptance/run").path,
                       "--toolchain", frameworks.built.appendingPathComponent("toolchain").path, "--target", frameworks.flags.triple]
        command += frameworks.flags.swiftc_flags.map { "--swiftc-flag=" + $0 }
        command += frameworks.flags.clang_flags.map { "--clang-flag=" + $0 }
        command += frameworks.flags.link_flags.map { "--link-flag=" + $0 }
        let ended = try execute(command, seconds: 1800)
        let lines = ended.output.split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.count, 5, ended.everything)
        XCTAssertEqual(lines.filter { $0.hasPrefix("1 ") || $0.hasPrefix("2 ") || $0.hasPrefix("3 ") },
                       ["1 selector-perform: pass", "2 objc-interop: pass", "3 bridging: pass"], ended.errors)
    }
}
