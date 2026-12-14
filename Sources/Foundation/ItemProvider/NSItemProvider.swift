// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/NSItemProvider (docs/spec/Foundation/NSItemProvider.md),
// from https://developer.apple.com/documentation/foundation/nsitemprovider,
// https://developer.apple.com/documentation/foundation/nsitemproviderwriting,
// https://developer.apple.com/documentation/foundation/nsitemproviderreading,
// https://developer.apple.com/documentation/foundation/nsextensionitem and the pages of their
// members. The Objective-C selectors are the ones those pages give for Objective-C.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

// MARK: - Supporting types

/// The pages give no raw values; `rawValue` and `init(rawValue:)` are left to the oracle (memo, U-R1).
@objc public enum NSItemProviderRepresentationVisibility: Int, Sendable {
    case all
    case team
    @available(iOS, unavailable)
    case group
    case ownProcess

    public init?(rawValue: Int) {
        nashiUnimplemented("NSItemProviderRepresentationVisibility.init(rawValue:)")
    }

    public var rawValue: Int {
        nashiUnimplemented("NSItemProviderRepresentationVisibility.rawValue")
    }
}

public struct NSItemProviderFileOptions: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static var openInPlace: NSItemProviderFileOptions {
        nashiUnimplemented("NSItemProviderFileOptions.openInPlace")
    }
}

// MARK: - The protocols

@objc public protocol NSItemProviderWriting: NSObjectProtocol {
    @objc static var writableTypeIdentifiersForItemProvider: [String] { get }

    @objc optional var writableTypeIdentifiersForItemProvider: [String] { get }

    @objc(itemProviderVisibilityForRepresentationWithTypeIdentifier:)
    optional static func itemProviderVisibilityForRepresentation(withTypeIdentifier typeIdentifier: String) -> NSItemProviderRepresentationVisibility

    @objc(itemProviderVisibilityForRepresentationWithTypeIdentifier:)
    optional func itemProviderVisibilityForRepresentation(withTypeIdentifier typeIdentifier: String) -> NSItemProviderRepresentationVisibility

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress?
}

@objc public protocol NSItemProviderReading: NSObjectProtocol {
    @objc static var readableTypeIdentifiersForItemProvider: [String] { get }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self
}

// MARK: - NSItemProvider

@objc(NSItemProvider)
open class NSItemProvider: NSObject, NSCopying {
    public typealias CompletionHandler = @Sendable ((any NSSecureCoding)?, (any Error)?) -> Void

    public typealias LoadHandler = @Sendable (NSItemProvider.CompletionHandler?, AnyClass?, [AnyHashable: Any]?) -> Void

    /// The pages give no raw values; `rawValue` and `init(rawValue:)` are left to the oracle (memo, U-R2).
    public enum ErrorCode: RawRepresentable, Sendable {
        case unknownError
        case itemUnavailableError
        case unexpectedValueClassError
        case unavailableCoercionError

        public init?(rawValue: Int) {
            nashiUnimplemented("NSItemProvider.ErrorCode.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("NSItemProvider.ErrorCode.rawValue")
        }
    }

    public static var errorDomain: String {
        nashiUnimplemented("NSItemProvider.errorDomain")
    }

    // Creating an item provider

    public override init() {
        nashiUnimplemented("NSItemProvider.init()")
    }

    @objc(initWithObject:)
    public convenience init(object: any NSItemProviderWriting) {
        nashiUnimplemented("NSItemProvider.init(object:)")
    }

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use initWithObject: instead.")
    @objc(initWithItem:typeIdentifier:)
    public init(item: (any NSSecureCoding)?, typeIdentifier: String?) {
        nashiUnimplemented("NSItemProvider.init(item:typeIdentifier:)")
    }

    @objc(initWithContentsOfURL:)
    public convenience init?(contentsOf fileURL: URL!) {
        nashiUnimplemented("NSItemProvider.init(contentsOf:)")
    }

    // Configuring the provider

    open var suggestedName: String? {
        get { nashiUnimplemented("NSItemProvider.suggestedName") }
        set { nashiUnimplemented("NSItemProvider.suggestedName") }
    }

    // Querying the provider's contents

    open var registeredTypeIdentifiers: [String] {
        nashiUnimplemented("NSItemProvider.registeredTypeIdentifiers")
    }

    @objc(registeredTypeIdentifiersWithFileOptions:)
    open func registeredTypeIdentifiers(fileOptions: NSItemProviderFileOptions = []) -> [String] {
        nashiUnimplemented("NSItemProvider.registeredTypeIdentifiers(fileOptions:)")
    }

    @objc(hasItemConformingToTypeIdentifier:)
    open func hasItemConformingToTypeIdentifier(_ typeIdentifier: String) -> Bool {
        nashiUnimplemented("NSItemProvider.hasItemConformingToTypeIdentifier(_:)")
    }

    @objc(hasRepresentationConformingToTypeIdentifier:fileOptions:)
    open func hasRepresentationConforming(toTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions = []) -> Bool {
        nashiUnimplemented("NSItemProvider.hasRepresentationConforming(toTypeIdentifier:fileOptions:)")
    }

    @objc(canLoadObjectOfClass:)
    open func canLoadObject(ofClass aClass: any NSItemProviderReading.Type) -> Bool {
        nashiUnimplemented("NSItemProvider.canLoadObject(ofClass:)")
    }

    // Registering data, files and objects

    @objc(registerDataRepresentationForTypeIdentifier:visibility:loadHandler:)
    open func registerDataRepresentation(forTypeIdentifier typeIdentifier: String, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress?) {
        nashiUnimplemented("NSItemProvider.registerDataRepresentation(forTypeIdentifier:visibility:loadHandler:)")
    }

    @objc(registerFileRepresentationForTypeIdentifier:fileOptions:visibility:loadHandler:)
    open func registerFileRepresentation(forTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions = [], visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress?) {
        nashiUnimplemented("NSItemProvider.registerFileRepresentation(forTypeIdentifier:fileOptions:visibility:loadHandler:)")
    }

    @objc(registerObject:visibility:)
    open func registerObject(_ object: any NSItemProviderWriting, visibility: NSItemProviderRepresentationVisibility) {
        nashiUnimplemented("NSItemProvider.registerObject(_:visibility:)")
    }

    @objc(registerObjectOfClass:visibility:loadHandler:)
    open func registerObject(ofClass aClass: any NSItemProviderWriting.Type, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable ((any NSItemProviderWriting)?, (any Error)?) -> Void) -> Progress?) {
        nashiUnimplemented("NSItemProvider.registerObject(ofClass:visibility:loadHandler:)")
    }

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use registerObjectOfClass:visibility:loadHandler: instead.")
    @objc(registerItemForTypeIdentifier:loadHandler:)
    open func registerItem(forTypeIdentifier typeIdentifier: String, loadHandler: @escaping NSItemProvider.LoadHandler) {
        nashiUnimplemented("NSItemProvider.registerItem(forTypeIdentifier:loadHandler:)")
    }

    // Loading the provider's contents

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use loadObjectOfClass:completionHandler: instead.")
    @objc(loadItemForTypeIdentifier:options:completionHandler:)
    open func loadItem(forTypeIdentifier typeIdentifier: String, options: [AnyHashable: Any]? = nil, completionHandler: NSItemProvider.CompletionHandler? = nil) {
        nashiUnimplemented("NSItemProvider.loadItem(forTypeIdentifier:options:completionHandler:)")
    }

    @objc(loadDataRepresentationForTypeIdentifier:completionHandler:)
    open func loadDataRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress {
        nashiUnimplemented("NSItemProvider.loadDataRepresentation(forTypeIdentifier:completionHandler:)")
    }

    @objc(loadFileRepresentationForTypeIdentifier:completionHandler:)
    open func loadFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, (any Error)?) -> Void) -> Progress {
        nashiUnimplemented("NSItemProvider.loadFileRepresentation(forTypeIdentifier:completionHandler:)")
    }

    @objc(loadInPlaceFileRepresentationForTypeIdentifier:completionHandler:)
    open func loadInPlaceFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress {
        nashiUnimplemented("NSItemProvider.loadInPlaceFileRepresentation(forTypeIdentifier:completionHandler:)")
    }

    @objc(loadObjectOfClass:completionHandler:)
    open func loadObject(ofClass aClass: any NSItemProviderReading.Type, completionHandler: @escaping @Sendable ((any NSItemProviderReading)?, (any Error)?) -> Void) -> Progress {
        nashiUnimplemented("NSItemProvider.loadObject(ofClass:completionHandler:)")
    }

    // NSCopying

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSItemProvider.copy(with:)")
    }
}

// The generic forms for Swift value types bridged to a conforming class (String to NSString, URL to NSURL).
extension NSItemProvider {
    public func canLoadObject<T>(ofClass: T.Type) -> Bool where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderReading {
        nashiUnimplemented("NSItemProvider.canLoadObject(ofClass:)")
    }

    @preconcurrency
    public func loadObject<T>(ofClass: T.Type, completionHandler: @escaping @Sendable (T?, (any Error)?) -> Void) -> Progress where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderReading {
        nashiUnimplemented("NSItemProvider.loadObject(ofClass:completionHandler:)")
    }

    @preconcurrency
    public func registerObject<T>(ofClass: T.Type, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@Sendable (T?, (any Error)?) -> Void) -> Progress?) where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderWriting {
        nashiUnimplemented("NSItemProvider.registerObject(ofClass:visibility:loadHandler:)")
    }
}

// MARK: - NSExtensionItem

public var NSExtensionItemAttributedTitleKey: String {
    nashiUnimplemented("NSExtensionItemAttributedTitleKey")
}

public var NSExtensionItemAttributedContentTextKey: String {
    nashiUnimplemented("NSExtensionItemAttributedContentTextKey")
}

public var NSExtensionItemAttachmentsKey: String {
    nashiUnimplemented("NSExtensionItemAttachmentsKey")
}

@objc(NSExtensionItem)
open class NSExtensionItem: NSObject, NSCopying, NSSecureCoding {
    // The inherited initializer of NSObject, restated because init(coder:) is declared here.
    public override init() {
        nashiUnimplemented("NSExtensionItem.init()")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSExtensionItem.init(coder:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSExtensionItem.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSExtensionItem.supportsSecureCoding")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSExtensionItem.copy(with:)")
    }

    // The pages declare the two attributed strings @NSCopying; a setter stores a copy (memo, U-X3).
    open var attributedTitle: NSAttributedString? {
        get { nashiUnimplemented("NSExtensionItem.attributedTitle") }
        set { nashiUnimplemented("NSExtensionItem.attributedTitle") }
    }

    open var attributedContentText: NSAttributedString? {
        get { nashiUnimplemented("NSExtensionItem.attributedContentText") }
        set { nashiUnimplemented("NSExtensionItem.attributedContentText") }
    }

    open var attachments: [NSItemProvider]? {
        get { nashiUnimplemented("NSExtensionItem.attachments") }
        set { nashiUnimplemented("NSExtensionItem.attachments") }
    }

    open var userInfo: [AnyHashable: Any]? {
        get { nashiUnimplemented("NSExtensionItem.userInfo") }
        set { nashiUnimplemented("NSExtensionItem.userInfo") }
    }
}

// MARK: - The conformances the protocol pages list

extension NSString: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSString.writableTypeIdentifiersForItemProvider")
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        nashiUnimplemented("NSString.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)")
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSString.readableTypeIdentifiersForItemProvider")
    }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        nashiUnimplemented("NSString.object(withItemProviderData:typeIdentifier:)")
    }
}

extension NSURL: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSURL.writableTypeIdentifiersForItemProvider")
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        nashiUnimplemented("NSURL.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)")
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSURL.readableTypeIdentifiersForItemProvider")
    }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        nashiUnimplemented("NSURL.object(withItemProviderData:typeIdentifier:)")
    }
}

extension NSAttributedString: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSAttributedString.writableTypeIdentifiersForItemProvider")
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        nashiUnimplemented("NSAttributedString.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)")
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSAttributedString.readableTypeIdentifiersForItemProvider")
    }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        nashiUnimplemented("NSAttributedString.object(withItemProviderData:typeIdentifier:)")
    }
}

extension NSUserActivity: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSUserActivity.writableTypeIdentifiersForItemProvider")
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        nashiUnimplemented("NSUserActivity.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)")
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        nashiUnimplemented("NSUserActivity.readableTypeIdentifiersForItemProvider")
    }

    @objc(objectWithItemProviderData:typeIdentifier:error:)
    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        nashiUnimplemented("NSUserActivity.object(withItemProviderData:typeIdentifier:)")
    }
}
