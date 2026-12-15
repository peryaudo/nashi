// SPDX-License-Identifier: Apache-2.0
// The classes NSCharacterSet and NSMutableCharacterSet, declared from
// https://developer.apple.com/documentation/foundation/nscharacterset,
// https://developer.apple.com/documentation/foundation/nsmutablecharacterset and the pages of
// their members (docs/spec/Foundation/CharacterSet.md). NSMutableCharacterSet declares no
// initializer, so it inherits those of NSCharacterSet, which its pages list again.
// longCharacterIsMember(_:) takes UInt32: UTF32Char has no page (docs/known-gaps.md).

import ObjectiveC
import FoundationEssentials

// The simulator recorded this constant in docs/spec/Foundation/CharacterSet.md Q19.
public var NSOpenStepUnicodeReservedBase: Int { 0xF400 }

@objc(NSCharacterSet)
open class NSCharacterSet: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    weak var bridgeOwner: CharacterSet.BridgeCache?

    var value: CharacterSet {
        willSet { bridgeOwner?.forget(self) }
    }

    var valueSnapshot: CharacterSet {
        var snapshot = value
        snapshot.bridgesAsMutable = self is NSMutableCharacterSet
        return snapshot
    }

    public override init() {
        value = CharacterSet()
        super.init()
    }

    init(value: CharacterSet) {
        self.value = value
        super.init()
    }

    public required init(coder: NSCoder) {
        value = Self.decodedValue(from: coder)
        super.init()
    }

    public convenience init(charactersIn aString: String) {
        self.init(value: CharacterSet(charactersIn: aString))
        if type(of: self) == NSCharacterSet.self {
            object_setClass(self, StringCharacterSetReference.self)
        }
    }

    @available(swift, obsoleted: 3, renamed: "init(charactersIn:)")
    public convenience init(charactersInString aString: String) {
        self.init(charactersIn: aString)
    }

    public convenience init(range aRange: NSRange) {
        self.init(value: CharacterSet(range: aRange))
    }

    public convenience init(bitmapRepresentation data: Data) {
        self.init(value: CharacterSet(bitmapRepresentation: data))
    }

    public convenience init?(contentsOfFile fName: String) {
        guard let value = CharacterSet(contentsOfFile: fName) else { return nil }
        self.init(value: value)
    }

    // The keyed-archive probes in docs/spec/Foundation/CharacterSet.md Q17 return true.
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        encodeValue(with: coder)
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        self is NSMutableCharacterSet ? NSMutableCharacterSet(value: value) : self
    }

    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        NSMutableCharacterSet(value: value)
    }

    open class var alphanumerics: CharacterSet { .alphanumerics }

    open class var capitalizedLetters: CharacterSet { .capitalizedLetters }

    open class var controlCharacters: CharacterSet { .controlCharacters }

    open class var decimalDigits: CharacterSet { .decimalDigits }

    open class var decomposables: CharacterSet { .decomposables }

    open class var illegalCharacters: CharacterSet { .illegalCharacters }

    open class var letters: CharacterSet { .letters }

    open class var lowercaseLetters: CharacterSet { .lowercaseLetters }

    open class var newlines: CharacterSet { .newlines }

    open class var nonBaseCharacters: CharacterSet { .nonBaseCharacters }

    open class var punctuationCharacters: CharacterSet { .punctuationCharacters }

    open class var symbols: CharacterSet { .symbols }

    open class var uppercaseLetters: CharacterSet { .uppercaseLetters }

    open class var whitespacesAndNewlines: CharacterSet { .whitespacesAndNewlines }

    open class var whitespaces: CharacterSet { .whitespaces }

    open class var urlFragmentAllowed: CharacterSet { .urlFragmentAllowed }

    open class var urlHostAllowed: CharacterSet { .urlHostAllowed }

    open class var urlPasswordAllowed: CharacterSet { .urlPasswordAllowed }

    open class var urlPathAllowed: CharacterSet { .urlPathAllowed }

    open class var urlQueryAllowed: CharacterSet { .urlQueryAllowed }

    open class var urlUserAllowed: CharacterSet { .urlUserAllowed }

    open var bitmapRepresentation: Data { value.bitmapRepresentation }

    open var inverted: CharacterSet { value.inverted }

    open func characterIsMember(_ aCharacter: unichar) -> Bool {
        value.holds(UInt32(aCharacter))
    }

    open func longCharacterIsMember(_ theLongChar: UInt32) -> Bool {
        value.holds(theLongChar)
    }

    open func hasMemberInPlane(_ thePlane: UInt8) -> Bool {
        value.hasMember(inPlane: thePlane)
    }

    open func isSuperset(of theOtherSet: CharacterSet) -> Bool {
        value.isSuperset(of: theOtherSet)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSCharacterSet else { return false }
        return value == other.value
    }

    open override var hash: Int { value.hashValue }

}

@objc(NSMutableCharacterSet)
open class NSMutableCharacterSet: NSCharacterSet {
    open class func alphanumeric() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .alphanumerics) }

    open class func capitalizedLetter() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .capitalizedLetters) }

    open class func control() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .controlCharacters) }

    open class func decimalDigit() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .decimalDigits) }

    open class func decomposable() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .decomposables) }

    open class func illegal() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .illegalCharacters) }

    open class func letter() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .letters) }

    open class func lowercaseLetter() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .lowercaseLetters) }

    open class func newline() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .newlines) }

    open class func nonBase() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .nonBaseCharacters) }

    open class func punctuation() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .punctuationCharacters) }

    open class func symbol() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .symbols) }

    open class func uppercaseLetter() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .uppercaseLetters) }

    open class func whitespaceAndNewline() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .whitespacesAndNewlines) }

    open class func whitespace() -> NSMutableCharacterSet { NSMutableCharacterSet(value: .whitespaces) }

    open func addCharacters(in aRange: NSRange) {
        value.formUnion(CharacterSet(range: aRange))
    }

    open func removeCharacters(in aRange: NSRange) {
        value.removeRange(CharacterSet(range: aRange))
    }

    open func addCharacters(in aString: String) {
        value.insert(charactersIn: aString)
    }

    open func removeCharacters(in aString: String) {
        value.remove(charactersIn: aString)
    }

    open func formUnion(with otherSet: CharacterSet) {
        value.formUnion(otherSet)
    }

    open func formIntersection(with otherSet: CharacterSet) {
        value.formIntersection(otherSet)
    }

    open func invert() {
        value.invert()
    }
}

// String initialization keeps the immutable archive class (memo Q17).
// This concrete subclass adds no stored properties to the allocation.
private final class StringCharacterSetReference: NSMutableCharacterSet {
    override var classForKeyedArchiver: AnyClass? { NSCharacterSet.self }
}

extension NSCharacterSet: _HasCustomAnyHashableRepresentation {
    @nonobjc public func _toCustomAnyHashable() -> AnyHashable? { AnyHashable(value) }
}
