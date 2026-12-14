// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/NSItemProvider (docs/spec/Foundation/NSItemProvider.md),
// from https://developer.apple.com/documentation/foundation/nsitemprovider,
// https://developer.apple.com/documentation/foundation/nsitemproviderwriting,
// https://developer.apple.com/documentation/foundation/nsitemproviderreading,
// https://developer.apple.com/documentation/foundation/nsextensionitem and the pages of their
// members. The Objective-C selectors are the ones those pages give for Objective-C.

import Dispatch
import ObjectiveC
import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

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

public protocol NSItemProviderReading: NSObjectProtocol {
    static var readableTypeIdentifiersForItemProvider: [String] { get }

    static func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self
}

// MARK: - NSItemProvider

@objc(NSItemProvider)
open class NSItemProvider: NSObject, NSCopying {
    public typealias CompletionHandler = @Sendable ((any NSSecureCoding)?, (any Error)?) -> Void

    public typealias LoadHandler = @Sendable (NSItemProvider.CompletionHandler?, AnyClass?, [AnyHashable: Any]?) -> Void

    public struct ErrorCode: RawRepresentable, Sendable, Equatable {
        public let rawValue: Int

        public init?(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let unknownError = Self(rawValue: -1)!
        public static let itemUnavailableError = Self(rawValue: -1000)!
        public static let unexpectedValueClassError = Self(rawValue: -1100)!
        public static let unavailableCoercionError = Self(rawValue: -1200)!
    }

    public static var errorDomain: String { "NSItemProviderErrorDomain" }

    private typealias DataCompletion = @Sendable (Data?, (any Error)?) -> Void
    private typealias FileCompletion = @Sendable (URL?, Bool, (any Error)?) -> Void

    private enum Payload {
        case data(@Sendable (@escaping DataCompletion) -> Progress?)
        case file(@Sendable (@escaping FileCompletion) -> Progress?)
        case object(@Sendable (@escaping @Sendable ((any NSItemProviderWriting)?, (any Error)?) -> Void) -> Progress?)
        case item(any NSSecureCoding)
        case legacy(LoadHandler)
    }

    private struct Representation: @unchecked Sendable {
        let identifier: String
        let options: NSItemProviderFileOptions
        let payload: Payload

        func loadData(_ completion: @escaping DataCompletion) {
            switch payload {
            case .data(let handler):
                _ = handler(completion)
            case .file(let handler):
                _ = handler { url, _, error in
                    guard let url, error == nil else { completion(nil, error); return }
                    do { completion(try Data(contentsOf: url), nil) }
                    catch { completion(nil, error) }
                }
            case .object(let handler):
                let identifier = identifier
                _ = handler { object, error in
                    guard let object, error == nil else { completion(nil, error); return }
                    _ = object.loadData(withTypeIdentifier: identifier, forItemProviderCompletionHandler: completion)
                }
            case .item(let item as NSData):
                completion(item as Data, nil)
            case .item(let writer as any NSItemProviderWriting):
                _ = writer.loadData(withTypeIdentifier: identifier, forItemProviderCompletionHandler: completion)
            case .legacy(let handler):
                handler({ item, error in completion((item as? NSData).map { $0 as Data }, error) }, nil, nil)
            default:
                completion(nil, nil)
            }
        }
    }

    private struct State: Sendable {
        var representations: [Representation] = []
        var suggestedName: String?
    }

    private let state = Mutex(State())

    private var representations: [Representation] {
        state.withLock { $0.representations }
    }

    private func register(_ identifier: String, options: NSItemProviderFileOptions = [], _ payload: Payload) {
        let entry = Representation(identifier: identifier, options: options, payload: payload)
        let key = identifier.lowercased()
        state.withLock {
            guard !$0.representations.contains(where: { $0.identifier.lowercased() == key }) else { return }
            $0.representations.append(entry)
        }
    }

    private func representation(for identifier: String) -> Representation? {
        let snapshot = representations
        let key = identifier.lowercased()
        return snapshot.first { $0.identifier.lowercased() == key }
            ?? snapshot.first { ItemProviderTypes.conforms($0.identifier, to: identifier) }
    }

    private static func unavailable(_ identifier: String) -> NSError {
        NSError(domain: errorDomain, code: ErrorCode.itemUnavailableError.rawValue,
                userInfo: [NSLocalizedDescriptionKey: "Cannot load representation of type \(identifier)"])
    }

    // Creating an item provider

    public override init() {
        super.init()
    }

    @objc(initWithObject:)
    public convenience init(object: any NSItemProviderWriting) {
        self.init()
        registerObject(object, visibility: .all)
    }

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use initWithObject: instead.")
    @objc(initWithItem:typeIdentifier:)
    public init(item: (any NSSecureCoding)?, typeIdentifier: String?) {
        super.init()
        if let item {
            precondition(typeIdentifier != nil, "A non-nil item requires a type identifier")
            register(typeIdentifier!, .item(item))
        }
    }

    @objc(initWithContentsOfURL:)
    public convenience init?(contentsOf fileURL: URL!) {
        self.init()
        guard let fileURL else { return }
        registerFileRepresentation(forTypeIdentifier: ItemProviderTypes.identifier(for: fileURL.pathExtension),
                                   visibility: .all) { completion in
            completion(fileURL, false, nil)
            return nil
        }
        registerObject(fileURL as NSURL, visibility: .all)
    }

    // Configuring the provider

    open var suggestedName: String? {
        get { state.withLock { $0.suggestedName } }
        set { state.withLock { $0.suggestedName = newValue } }
    }

    // Querying the provider's contents

    open var registeredTypeIdentifiers: [String] {
        representations.map(\.identifier)
    }

    @objc(registeredTypeIdentifiersWithFileOptions:)
    open func registeredTypeIdentifiers(fileOptions: NSItemProviderFileOptions = []) -> [String] {
        representations.filter { $0.options.isSuperset(of: fileOptions) }.map(\.identifier)
    }

    @objc(hasItemConformingToTypeIdentifier:)
    open func hasItemConformingToTypeIdentifier(_ typeIdentifier: String) -> Bool {
        hasRepresentationConforming(toTypeIdentifier: typeIdentifier)
    }

    @objc(hasRepresentationConformingToTypeIdentifier:fileOptions:)
    open func hasRepresentationConforming(toTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions = []) -> Bool {
        representations.contains {
            $0.options.isSuperset(of: fileOptions) && ItemProviderTypes.conforms($0.identifier, to: typeIdentifier)
        }
    }

    open func canLoadObject(ofClass aClass: any NSItemProviderReading.Type) -> Bool {
        aClass.readableTypeIdentifiersForItemProvider.contains(where: hasItemConformingToTypeIdentifier)
    }

    // Registering data, files and objects

    @objc(registerDataRepresentationForTypeIdentifier:visibility:loadHandler:)
    open func registerDataRepresentation(forTypeIdentifier typeIdentifier: String, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress?) {
        register(typeIdentifier, .data(loadHandler))
    }

    @objc(registerFileRepresentationForTypeIdentifier:fileOptions:visibility:loadHandler:)
    open func registerFileRepresentation(forTypeIdentifier typeIdentifier: String, fileOptions: NSItemProviderFileOptions = [], visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress?) {
        register(typeIdentifier, options: fileOptions, .file(loadHandler))
    }

    @objc(registerObject:visibility:)
    open func registerObject(_ object: any NSItemProviderWriting, visibility: NSItemProviderRepresentationVisibility) {
        let identifiers = object.writableTypeIdentifiersForItemProvider ?? type(of: object).writableTypeIdentifiersForItemProvider
        let retained = ItemProviderTransfer(value: object)
        for identifier in identifiers {
            register(identifier, .object { completion in
                completion(retained.value, nil)
                return nil
            })
        }
    }

    @objc(registerObjectOfClass:visibility:loadHandler:)
    open func registerObject(ofClass aClass: any NSItemProviderWriting.Type, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@escaping @Sendable ((any NSItemProviderWriting)?, (any Error)?) -> Void) -> Progress?) {
        for identifier in aClass.writableTypeIdentifiersForItemProvider {
            register(identifier, .object(loadHandler))
        }
    }

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use registerObjectOfClass:visibility:loadHandler: instead.")
    @objc(registerItemForTypeIdentifier:loadHandler:)
    open func registerItem(forTypeIdentifier typeIdentifier: String, loadHandler: @escaping NSItemProvider.LoadHandler) {
        register(typeIdentifier, .legacy(loadHandler))
    }

    // Loading the provider's contents

    @available(iOS, introduced: 8.0, deprecated: 27.0, message: "Use loadObjectOfClass:completionHandler: instead.")
    @objc(loadItemForTypeIdentifier:options:completionHandler:)
    open func loadItem(forTypeIdentifier typeIdentifier: String, options: [AnyHashable: Any]? = nil, completionHandler: NSItemProvider.CompletionHandler? = nil) {
        let representation = ItemProviderTransfer(value: representation(for: typeIdentifier))
        if representation.value != nil {
            precondition(completionHandler != nil, "Loading a registered item requires a completion")
        }
        guard let completionHandler else { return }
        let arguments = ItemProviderTransfer(value: options)
        let complete: CompletionHandler = { item, error in
            let result = ItemProviderTransfer(value: item)
            DispatchQueue.global().async { completionHandler(result.value, error) }
        }
        DispatchQueue.main.async {
            guard let representation = representation.value else {
                complete(nil, Self.unavailable(typeIdentifier))
                return
            }
            switch representation.payload {
            case .legacy(let handler):
                handler(complete, nil, arguments.value)
            case .item(let item):
                // This API delivers a value across the provider boundary.
                let value = (item as? NSString).map { NSString(string: $0 as String) }
                complete(value ?? item, nil)
            default:
                representation.loadData { data, _ in
                    complete(data.map { $0 as NSData }, data == nil ? Self.unavailable(typeIdentifier) : nil)
                }
            }
        }
    }

    @objc(loadDataRepresentationForTypeIdentifier:completionHandler:)
    open func loadDataRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress {
        let progress = Progress()
        let complete: DataCompletion = { data, error in
            DispatchQueue.global().async {
                guard let data, error == nil else {
                    completionHandler(nil, Self.unavailable(typeIdentifier))
                    return
                }
                completionHandler(data, nil)
            }
        }
        if let representation = representation(for: typeIdentifier) {
            representation.loadData(complete)
        } else {
            complete(nil, nil)
        }
        return progress
    }

    @objc(loadFileRepresentationForTypeIdentifier:completionHandler:)
    open func loadFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, (any Error)?) -> Void) -> Progress {
        loadFile(for: typeIdentifier) { url, _, error in
            completionHandler(url, error)
        }
    }

    @objc(loadInPlaceFileRepresentationForTypeIdentifier:completionHandler:)
    open func loadInPlaceFileRepresentation(forTypeIdentifier typeIdentifier: String, completionHandler: @escaping @Sendable (URL?, Bool, (any Error)?) -> Void) -> Progress {
        loadFile(for: typeIdentifier, completionHandler)
    }

    private func loadFile(for identifier: String, _ completion: @escaping FileCompletion) -> Progress {
        let progress = Progress()
        let name = suggestedName
        let complete: @Sendable (URL?, Data?, (any Error)?) -> Void = { source, data, error in
            DispatchQueue.global().async {
                guard error == nil, source != nil || data != nil else {
                    completion(nil, false, Self.unavailable(identifier))
                    return
                }
                let manager = FileManager.default
                let directory = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
                let suffix = ItemProviderTypes.filenameExtension(for: identifier)
                let requestedName = name.map { URL(fileURLWithPath: $0).lastPathComponent }
                let fallback = source?.lastPathComponent ?? (suffix.map { "file." + $0 } ?? "file")
                let filename = requestedName.flatMap { $0.isEmpty || $0 == "." || $0 == ".." || $0 == "/" ? nil : $0 } ?? fallback
                let destination = directory.appendingPathComponent(filename)
                do {
                    try manager.createDirectory(at: directory, withIntermediateDirectories: false)
                    defer { try? manager.removeItem(at: directory) }
                    if let source { try manager.copyItem(at: source, to: destination) }
                    else if let data { try data.write(to: destination) }
                    completion(destination, false, nil)
                } catch {
                    completion(nil, false, Self.unavailable(identifier))
                }
            }
        }
        if let representation = representation(for: identifier) {
            if case .file(let handler) = representation.payload {
                _ = handler { url, _, error in complete(url, nil, error) }
            } else {
                representation.loadData { complete(nil, $0, $1) }
            }
        } else {
            complete(nil, nil, nil)
        }
        return progress
    }

    open func loadObject(ofClass aClass: any NSItemProviderReading.Type, completionHandler: @escaping @Sendable ((any NSItemProviderReading)?, (any Error)?) -> Void) -> Progress {
        let progress = Progress()
        let reader = ItemProviderTransfer(value: aClass)
        let className = String(describing: aClass)
        let complete: @Sendable ((any NSItemProviderReading)?) -> Void = { object in
            let result = ItemProviderTransfer(value: object)
            DispatchQueue.global().async {
                let error = result.value == nil
                    ? NSError(domain: Self.errorDomain, code: ErrorCode.unavailableCoercionError.rawValue,
                              userInfo: [NSLocalizedDescriptionKey: "Could not coerce an item to class \(className)"])
                    : nil
                completionHandler(result.value, error)
            }
        }
        for type in aClass.readableTypeIdentifiersForItemProvider {
            guard let representation = representation(for: type) else { continue }
            let identifier = representation.identifier
            let decode: DataCompletion = { data, error in
                let object = data.flatMap { bytes in
                    error == nil ? try? reader.value.object(withItemProviderData: bytes, typeIdentifier: identifier) : nil
                }
                complete(object)
            }
            switch representation.payload {
            case .item(let item as any NSItemProviderReading) where Swift.type(of: item) == aClass:
                complete(item)
            case .object(let handler):
                _ = handler { writer, error in
                    guard let writer, error == nil else { complete(nil); return }
                    if let object = writer as? any NSItemProviderReading, object.isKind(of: reader.value) {
                        complete(object)
                    } else {
                        _ = writer.loadData(withTypeIdentifier: identifier, forItemProviderCompletionHandler: decode)
                    }
                }
            default:
                representation.loadData(decode)
            }
            return progress
        }
        complete(nil)
        return progress
    }

    // NSCopying

    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSItemProvider()
        let snapshot = state.withLock { $0 }
        copy.state.withLock { $0 = snapshot }
        return copy
    }
}

// The generic forms for Swift value types bridged to a conforming class (String to NSString, URL to NSURL).
extension NSItemProvider {
    public func canLoadObject<T>(ofClass: T.Type) -> Bool where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderReading {
        canLoadObject(ofClass: T._ObjectiveCType.self)
    }

    @preconcurrency
    public func loadObject<T>(ofClass: T.Type, completionHandler: @escaping @Sendable (T?, (any Error)?) -> Void) -> Progress where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderReading {
        loadObject(ofClass: T._ObjectiveCType.self) { object, error in
            var value: T?
            if let object = object as? T._ObjectiveCType {
                T._conditionallyBridgeFromObjectiveC(object, result: &value)
            }
            completionHandler(value, error)
        }
    }

    @preconcurrency
    public func registerObject<T>(ofClass: T.Type, visibility: NSItemProviderRepresentationVisibility, loadHandler: @escaping @Sendable (@Sendable (T?, (any Error)?) -> Void) -> Progress?) where T: _ObjectiveCBridgeable, T._ObjectiveCType: NSItemProviderWriting {
        registerObject(ofClass: T._ObjectiveCType.self, visibility: visibility) { completion in
            loadHandler { value, error in completion(value?._bridgeToObjectiveC(), error) }
        }
    }
}

// MARK: - NSExtensionItem

public let NSExtensionItemAttributedTitleKey = "NSExtensionItemAttributedTitleKey"
public let NSExtensionItemAttributedContentTextKey = "NSExtensionItemAttributedContentTextKey"
public let NSExtensionItemAttachmentsKey = "NSExtensionItemAttachmentsKey"

@objc(NSExtensionItem)
open class NSExtensionItem: NSObject, NSCopying, NSSecureCoding {
    public override init() {
        super.init()
    }

    public required init?(coder: NSCoder) {
        super.init()
        if coder.requiresSecureCoding && coder.containsValue(forKey: "userInfo") {
            coder.failWithError(codingError())
            return nil
        }
        userInfo = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSNumber.self,
                                          NSData.self, NSArray.self, NSSet.self, NSDate.self,
                                          NSURL.self, NSNull.self], forKey: "userInfo") as? [AnyHashable: Any]
    }

    open func encode(with coder: NSCoder) {
        coder.encode(userInfo, forKey: "userInfo")
    }

    open class var supportsSecureCoding: Bool { true }

    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = NSExtensionItem()
        copy.userInfo = userInfo
        if let attachments {
            copy.attachments = attachments.map { $0.copy(with: zone) as! NSItemProvider }
        }
        return copy
    }

    private func attributedValue(for key: String) -> NSAttributedString? {
        guard let value = userInfo?[key] else { return nil }
        precondition(!(value is NSAttributedString), "Use the attributed property to store an attributed string")
        guard let data = value as? Data else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data)
    }

    private func setAttributedValue(_ value: NSAttributedString?, for key: String) {
        guard let value else { setValue(nil, for: key); return }
        do {
            let bytes = try NSKeyedArchiver.archivedData(withRootObject: value.copy(), requiringSecureCoding: true)
            setValue(NSConcreteMutableData(data: bytes), for: key)
        } catch {
            preconditionFailure("Cannot encode the attributed value: \(error)")
        }
    }

    open var attributedTitle: NSAttributedString? {
        get { attributedValue(for: NSExtensionItemAttributedTitleKey) }
        set { setAttributedValue(newValue, for: NSExtensionItemAttributedTitleKey) }
    }

    open var attributedContentText: NSAttributedString? {
        get { attributedValue(for: NSExtensionItemAttributedContentTextKey) }
        set { setAttributedValue(newValue, for: NSExtensionItemAttributedContentTextKey) }
    }

    open var attachments: [NSItemProvider]? {
        get { userInfo?[NSExtensionItemAttachmentsKey] as? [NSItemProvider] }
        set { setValue(newValue, for: NSExtensionItemAttachmentsKey) }
    }

    private func setValue(_ value: Any?, for key: String) {
        if let value {
            var entries = userInfo ?? [:]
            entries[key] = value
            userInfo = entries
        } else if var entries = userInfo {
            entries[key] = nil
            userInfo = entries
        }
    }

    open var userInfo: [AnyHashable: Any]? = [:]
}

// NSExtensionItem exposes the mutable data backing through userInfo (U-X7).
@objc(NSConcreteMutableData)
private final class NSConcreteMutableData: NSMutableData {}

// MARK: - The conformances the protocol pages list

extension NSString: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        ["public.utf8-plain-text"]
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        guard Self.writableTypeIdentifiersForItemProvider.contains(typeIdentifier.lowercased()) else {
            completionHandler(nil, codingError())
            return nil
        }
        completionHandler(Data((self as String).utf8), nil)
        return nil
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        ["public.utf8-plain-text", "public.utf16-external-plain-text", "public.utf16-plain-text", "public.plain-text", "public.url"]
    }

    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        let encoding: String.Encoding
        switch typeIdentifier.lowercased() {
        case "public.utf16-plain-text": encoding = .utf16LittleEndian
        case "public.utf16-external-plain-text": encoding = .utf16
        case "public.plain-text", "public.utf8-plain-text", "public.url": encoding = .utf8
        default: throw codingError()
        }
        guard let value = NSString(data: data, encoding: encoding.rawValue) else { throw codingError() }
        if Self.self == NSMutableString.self, let mutable = NSMutableString(string: value as String) as? Self {
            return mutable
        }
        guard let result = value as? Self else { throw codingError() }
        return result
    }
}

extension NSURL: NSItemProviderWriting, NSItemProviderReading {
    @objc public var writableTypeIdentifiersForItemProvider: [String] {
        isFileURL ? ["public.file-url", "public.url"] : ["public.url"]
    }

    public class var writableTypeIdentifiersForItemProvider: [String] {
        ["public.url"]
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        guard writableTypeIdentifiersForItemProvider.contains(typeIdentifier.lowercased()), let absoluteString else {
            completionHandler(nil, codingError())
            return nil
        }
        completionHandler(Data(absoluteString.utf8), nil)
        return nil
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        ["public.url"]
    }

    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        guard let text = NSString(data: data, encoding: String.Encoding.utf8.rawValue),
              let url = NSURL(string: text as String) as? Self else { throw codingError() }
        return url
    }
}

extension NSAttributedString: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        ["com.apple.uikit.attributedstring", "com.apple.rtfd", "com.apple.flat-rtfd", "public.utf8-plain-text"]
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        switch typeIdentifier.lowercased() {
        case "com.apple.uikit.attributedstring":
            do {
                completionHandler(try NSKeyedArchiver.archivedData(withRootObject: self, requiringSecureCoding: true), nil)
            } catch {
                completionHandler(nil, error)
            }
        case "com.apple.rtfd":
            // The directory form has no single data payload (memo, U-P).
            completionHandler(nil, nil)
        case "public.utf8-plain-text":
            completionHandler(Data(string.utf8), nil)
        default:
            nashiUnimplemented("NSAttributedString.loadData(withTypeIdentifier:forItemProviderCompletionHandler:)")
        }
        return nil
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        ["com.apple.uikit.attributedstring", "com.apple.rtfd", "com.apple.flat-rtfd", "public.rtf", "com.apple.webarchive", "public.html", "public.utf8-plain-text", "public.plain-text"]
    }

    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        if typeIdentifier.lowercased() == "com.apple.uikit.attributedstring" {
            guard let value = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data) as? Self else {
                throw codingError()
            }
            return value
        }
        guard ItemProviderTypes.conforms(typeIdentifier, to: "public.plain-text") else {
            nashiUnimplemented("NSAttributedString.object(withItemProviderData:typeIdentifier:)")
        }
        let text = try NSString.object(withItemProviderData: data, typeIdentifier: typeIdentifier)
        guard let result = NSAttributedString(string: text as String) as? Self else { throw codingError() }
        return result
    }
}

extension NSUserActivity: NSItemProviderWriting, NSItemProviderReading {
    public class var writableTypeIdentifiersForItemProvider: [String] {
        ["com.apple.uikit.useractivity"]
    }

    @objc(loadDataWithTypeIdentifier:forItemProviderCompletionHandler:)
    public func loadData(withTypeIdentifier typeIdentifier: String, forItemProviderCompletionHandler completionHandler: @escaping @Sendable (Data?, (any Error)?) -> Void) -> Progress? {
        guard typeIdentifier.lowercased() == "com.apple.uikit.useractivity" else {
            completionHandler(nil, codingError())
            return nil
        }
        var fields: [String: Any] = ["activityType": activityType]
        fields["title"] = title
        fields["userInfo"] = userInfo
        do {
            let data = try PropertyListSerialization.data(fromPropertyList: fields, format: .binary, options: 0)
            completionHandler(data, nil)
        } catch {
            completionHandler(nil, error)
        }
        return nil
    }

    public class var readableTypeIdentifiersForItemProvider: [String] {
        ["com.apple.uikit.useractivity"]
    }

    public class func object(withItemProviderData data: Data, typeIdentifier: String) throws -> Self {
        guard typeIdentifier.lowercased() == "com.apple.uikit.useractivity",
              let fields = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let activityType = fields["activityType"] as? String, !activityType.isEmpty,
              let activity = NSUserActivity(activityType: activityType) as? Self else {
            throw codingError()
        }
        activity.title = fields["title"] as? String
        activity.userInfo = fields["userInfo"] as? [AnyHashable: Any]
        return activity
    }
}
