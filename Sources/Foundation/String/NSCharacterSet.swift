// SPDX-License-Identifier: Apache-2.0
// The classes NSCharacterSet and NSMutableCharacterSet, declared from
// https://developer.apple.com/documentation/foundation/nscharacterset,
// https://developer.apple.com/documentation/foundation/nsmutablecharacterset and the pages of
// their members (docs/spec/Foundation/CharacterSet.md). NSMutableCharacterSet declares no
// initializer, so it inherits those of NSCharacterSet, which its pages list again.
// longCharacterIsMember(_:) takes UInt32: UTF32Char has no page (docs/known-gaps.md).

import ObjectiveC
import FoundationEssentials

@objc(NSCharacterSet)
open class NSCharacterSet: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    public override init() {
        nashiUnimplemented("NSCharacterSet.init()")
    }

    public required init(coder: NSCoder) {
        nashiUnimplemented("NSCharacterSet.init(coder:)")
    }

    public convenience init(charactersIn aString: String) {
        nashiUnimplemented("NSCharacterSet.init(charactersIn:)")
    }

    public convenience init(charactersInString aString: String) {
        nashiUnimplemented("NSCharacterSet.init(charactersInString:)")
    }

    public convenience init(range aRange: NSRange) {
        nashiUnimplemented("NSCharacterSet.init(range:)")
    }

    public convenience init(bitmapRepresentation data: Data) {
        nashiUnimplemented("NSCharacterSet.init(bitmapRepresentation:)")
    }

    public convenience init?(contentsOfFile fName: String) {
        nashiUnimplemented("NSCharacterSet.init(contentsOfFile:)")
    }

    open class var supportsSecureCoding: Bool { nashiUnimplemented("NSCharacterSet.supportsSecureCoding") }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSCharacterSet.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSCharacterSet.copy(with:)")
    }

    open func mutableCopy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSCharacterSet.mutableCopy(with:)")
    }

    open class var alphanumerics: CharacterSet { nashiUnimplemented("NSCharacterSet.alphanumerics") }

    open class var capitalizedLetters: CharacterSet { nashiUnimplemented("NSCharacterSet.capitalizedLetters") }

    open class var controlCharacters: CharacterSet { nashiUnimplemented("NSCharacterSet.controlCharacters") }

    open class var decimalDigits: CharacterSet { nashiUnimplemented("NSCharacterSet.decimalDigits") }

    open class var decomposables: CharacterSet { nashiUnimplemented("NSCharacterSet.decomposables") }

    open class var illegalCharacters: CharacterSet { nashiUnimplemented("NSCharacterSet.illegalCharacters") }

    open class var letters: CharacterSet { nashiUnimplemented("NSCharacterSet.letters") }

    open class var lowercaseLetters: CharacterSet { nashiUnimplemented("NSCharacterSet.lowercaseLetters") }

    open class var newlines: CharacterSet { nashiUnimplemented("NSCharacterSet.newlines") }

    open class var nonBaseCharacters: CharacterSet { nashiUnimplemented("NSCharacterSet.nonBaseCharacters") }

    open class var punctuationCharacters: CharacterSet { nashiUnimplemented("NSCharacterSet.punctuationCharacters") }

    open class var symbols: CharacterSet { nashiUnimplemented("NSCharacterSet.symbols") }

    open class var uppercaseLetters: CharacterSet { nashiUnimplemented("NSCharacterSet.uppercaseLetters") }

    open class var whitespacesAndNewlines: CharacterSet { nashiUnimplemented("NSCharacterSet.whitespacesAndNewlines") }

    open class var whitespaces: CharacterSet { nashiUnimplemented("NSCharacterSet.whitespaces") }

    open class var urlFragmentAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlFragmentAllowed") }

    open class var urlHostAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlHostAllowed") }

    open class var urlPasswordAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlPasswordAllowed") }

    open class var urlPathAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlPathAllowed") }

    open class var urlQueryAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlQueryAllowed") }

    open class var urlUserAllowed: CharacterSet { nashiUnimplemented("NSCharacterSet.urlUserAllowed") }

    open var bitmapRepresentation: Data { nashiUnimplemented("NSCharacterSet.bitmapRepresentation") }

    open var inverted: CharacterSet { nashiUnimplemented("NSCharacterSet.inverted") }

    open func characterIsMember(_ aCharacter: unichar) -> Bool {
        nashiUnimplemented("NSCharacterSet.characterIsMember(_:)")
    }

    open func longCharacterIsMember(_ theLongChar: UInt32) -> Bool {
        nashiUnimplemented("NSCharacterSet.longCharacterIsMember(_:)")
    }

    open func hasMemberInPlane(_ thePlane: UInt8) -> Bool {
        nashiUnimplemented("NSCharacterSet.hasMemberInPlane(_:)")
    }

    open func isSuperset(of theOtherSet: CharacterSet) -> Bool {
        nashiUnimplemented("NSCharacterSet.isSuperset(of:)")
    }
}

@objc(NSMutableCharacterSet)
open class NSMutableCharacterSet: NSCharacterSet, @unchecked Sendable {
    open class func alphanumeric() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.alphanumeric()") }

    open class func capitalizedLetter() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.capitalizedLetter()") }

    open class func control() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.control()") }

    open class func decimalDigit() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.decimalDigit()") }

    open class func decomposable() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.decomposable()") }

    open class func illegal() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.illegal()") }

    open class func letter() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.letter()") }

    open class func lowercaseLetter() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.lowercaseLetter()") }

    open class func newline() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.newline()") }

    open class func nonBase() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.nonBase()") }

    open class func punctuation() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.punctuation()") }

    open class func symbol() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.symbol()") }

    open class func uppercaseLetter() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.uppercaseLetter()") }

    open class func whitespaceAndNewline() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.whitespaceAndNewline()") }

    open class func whitespace() -> NSMutableCharacterSet { nashiUnimplemented("NSMutableCharacterSet.whitespace()") }

    open func addCharacters(in aRange: NSRange) {
        nashiUnimplemented("NSMutableCharacterSet.addCharacters(in:)")
    }

    open func removeCharacters(in aRange: NSRange) {
        nashiUnimplemented("NSMutableCharacterSet.removeCharacters(in:)")
    }

    open func addCharacters(in aString: String) {
        nashiUnimplemented("NSMutableCharacterSet.addCharacters(in:)")
    }

    open func removeCharacters(in aString: String) {
        nashiUnimplemented("NSMutableCharacterSet.removeCharacters(in:)")
    }

    open func formUnion(with otherSet: CharacterSet) {
        nashiUnimplemented("NSMutableCharacterSet.formUnion(with:)")
    }

    open func formIntersection(with otherSet: CharacterSet) {
        nashiUnimplemented("NSMutableCharacterSet.formIntersection(with:)")
    }

    open func invert() {
        nashiUnimplemented("NSMutableCharacterSet.invert()")
    }
}
