// SPDX-License-Identifier: Apache-2.0
// Declaration-only types, from the reference pages indexed in
// docs/spec/Foundation/TypeIndex.md and api-docs/Foundation.json.
import ObjectiveC
import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

@objc(NSScanner)
public class Scanner: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("Scanner.init") }
}

@objc(NSDataDetector)
public class NSDataDetector: NSRegularExpression, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("NSDataDetector.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("NSDataDetector.init(coder:)") }
}

public class NSCache<KeyType: AnyObject, ObjectType: AnyObject>: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSCache.init") }
}

public class NSMapTable<KeyType: AnyObject, ObjectType: AnyObject>: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSMapTable.init") }
}

public class NSHashTable<ObjectType: AnyObject>: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSHashTable.init") }
}

public struct URLResource {}
public struct PersonNameComponents {}
public struct TermOfAddress {}
public struct PresentationIntent {}
public struct NSAttributedStringFormattingContextKey {}
public struct MeasurementFormatUnitUsage<UnitType: Dimension> {}
public struct AsyncCharacterSequence<Base: AsyncSequence> where Base.Element == UInt8 {}
public struct AsyncLineSequence<Base: AsyncSequence> where Base.Element == UInt8 {}
public struct AsyncUnicodeScalarSequence<Base: AsyncSequence> where Base.Element == UInt8 {}

public enum InflectionConcept {}
public enum NSGrammaticalCase {}
public enum NSGrammaticalDefiniteness {}
public enum NSGrammaticalDetermination {}
public enum NSGrammaticalPerson {}
public enum NSGrammaticalPronounType {}

public protocol NSFilePresenter: NSObjectProtocol {}
public protocol NSKeyedArchiverDelegate: NSObjectProtocol {}
public protocol NSKeyedUnarchiverDelegate: NSObjectProtocol {}
public protocol NSMetadataQueryDelegate: NSObjectProtocol {}
public protocol NetServiceDelegate: NSObjectProtocol {}
public protocol NetServiceBrowserDelegate: NSObjectProtocol {}
public protocol NSXPCProxyCreating {}
public protocol NSXPCListenerDelegate: NSObjectProtocol {}
public protocol NSExtensionRequestHandling: NSObjectProtocol {}
public protocol ProgressReporting: NSObjectProtocol {}
public protocol StreamDelegate: NSObjectProtocol {}
public protocol PortDelegate: NSObjectProtocol {}
public protocol NSMachPortDelegate: PortDelegate {}
public protocol XMLParserDelegate: NSObjectProtocol {}
public protocol NSURLConnectionDelegate: NSObjectProtocol {}
public protocol NSURLConnectionDataDelegate: NSURLConnectionDelegate {}
public protocol NSURLConnectionDownloadDelegate: NSURLConnectionDelegate {}

public func NSAllocateMemoryPages(_ bytes: Int) -> UnsafeMutableRawPointer { nashiUnimplemented("NSAllocateMemoryPages") }
public func NSCopyMemoryPages(_ source: UnsafeRawPointer, _ dest: UnsafeMutableRawPointer, _ bytes: Int) { nashiUnimplemented("NSCopyMemoryPages") }
public func NSDeallocateMemoryPages(_ ptr: UnsafeMutableRawPointer, _ bytes: Int) { nashiUnimplemented("NSDeallocateMemoryPages") }
public func NSLogPageSize() -> Int { nashiUnimplemented("NSLogPageSize") }
public func NSPageSize() -> Int { nashiUnimplemented("NSPageSize") }
public func NSRoundDownToMultipleOfPageSize(_ bytes: Int) -> Int { nashiUnimplemented("NSRoundDownToMultipleOfPageSize") }
public func NSRoundUpToMultipleOfPageSize(_ bytes: Int) -> Int { nashiUnimplemented("NSRoundUpToMultipleOfPageSize") }
public func NSStringFromProtocol(_ proto: Protocol) -> String { nashiUnimplemented("NSStringFromProtocol") }
public func NSProtocolFromString(_ namestr: String) -> Protocol? { nashiUnimplemented("NSProtocolFromString") }

@objc(NSOrthography)
public class NSOrthography: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSOrthography.init") }
}

@objc(NSLinguisticTagger)
public class NSLinguisticTagger: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSLinguisticTagger.init") }
}

@objc(NSPointerArray)
public class NSPointerArray: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSPointerArray.init") }
}

@objc(NSPurgeableData)
public class NSPurgeableData: NSMutableData {
    private init(unavailable: Void) { nashiUnimplemented("NSPurgeableData.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("NSPurgeableData.init(coder:)") }
}

@objc(NSListFormatter)
public class ListFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("ListFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("ListFormatter.init(coder:)") }
}

@objc(NSDateIntervalFormatter)
public class DateIntervalFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("DateIntervalFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("DateIntervalFormatter.init(coder:)") }
}

@objc(NSPersonNameComponentsFormatter)
public class PersonNameComponentsFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("PersonNameComponentsFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("PersonNameComponentsFormatter.init(coder:)") }
}

@objc(NSRelativeDateTimeFormatter)
public class RelativeDateTimeFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("RelativeDateTimeFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("RelativeDateTimeFormatter.init(coder:)") }
}

@objc(NSMeasurementFormatter)
public class MeasurementFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("MeasurementFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("MeasurementFormatter.init(coder:)") }
}

@objc(NSLengthFormatter)
public class LengthFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("LengthFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("LengthFormatter.init(coder:)") }
}

@objc(NSMassFormatter)
public class MassFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("MassFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("MassFormatter.init(coder:)") }
}

@objc(NSEnergyFormatter)
public class EnergyFormatter: Formatter {
    private init(unavailable: Void) { nashiUnimplemented("EnergyFormatter.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("EnergyFormatter.init(coder:)") }
}

@objc(NSUndoManager)
public class UndoManager: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UndoManager.init") }
}

@objc(NSBundleResourceRequest)
public class NSBundleResourceRequest: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSBundleResourceRequest.init") }
}

@objc(NSNotificationQueue)
public class NotificationQueue: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NotificationQueue.init") }
}

@objc(NSExtensionContext)
public class NSExtensionContext: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSExtensionContext.init") }
}

@objc(NSAssertionHandler)
public class NSAssertionHandler: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSAssertionHandler.init") }
}

@objc(NSException)
public class NSException: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSException.init") }
}

@objc(NSFileAccessIntent)
public class NSFileAccessIntent: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSFileAccessIntent.init") }
}

@objc(NSFileCoordinator)
public class NSFileCoordinator: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSFileCoordinator.init") }
}

@objc(NSFileHandle)
public class FileHandle: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("FileHandle.init") }
}

@objc(NSFileSecurity)
public class NSFileSecurity: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSFileSecurity.init") }
}

@objc(NSFileWrapper)
public class FileWrapper: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("FileWrapper.init") }
}

@objc(NSValueTransformer)
public class ValueTransformer: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("ValueTransformer.init") }
}

@objc(NSSecureUnarchiveFromDataTransformer)
public class NSSecureUnarchiveFromDataTransformer: ValueTransformer {
    private init(unavailable: Void) { nashiUnimplemented("NSSecureUnarchiveFromDataTransformer.init") }
}

@objc(NSUbiquitousKeyValueStore)
public class NSUbiquitousKeyValueStore: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSUbiquitousKeyValueStore.init") }
}

@objc(NSMetadataQuery)
public class NSMetadataQuery: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSMetadataQuery.init") }
}

@objc(NSMetadataItem)
public class NSMetadataItem: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSMetadataItem.init") }
}

@objc(NSURLCredentialStorage)
public class URLCredentialStorage: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("URLCredentialStorage.init") }
}

@objc(NSNetService)
public class NetService: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NetService.init") }
}

@objc(NSNetServiceBrowser)
public class NetServiceBrowser: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NetServiceBrowser.init") }
}

@objc(NSXPCConnection)
public class NSXPCConnection: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSXPCConnection.init") }
}

@objc(NSXPCInterface)
public class NSXPCInterface: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSXPCInterface.init") }
}

@objc(NSXPCCoder)
public class NSXPCCoder: NSCoder {
    private init(unavailable: Void) { nashiUnimplemented("NSXPCCoder.init") }
}

@objc(NSXPCListener)
public class NSXPCListener: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSXPCListener.init") }
}

@objc(NSXPCListenerEndpoint)
public class NSXPCListenerEndpoint: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSXPCListenerEndpoint.init") }
}

@objc(NSConditionLock)
public class NSConditionLock: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSConditionLock.init") }
}

@objc(NSPipe)
public class Pipe: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("Pipe.init") }
}

@objc(NSKeyValueSharedObservers)
public class NSKeyValueSharedObservers: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSKeyValueSharedObservers.init") }
}

@objc(NSKeyValueSharedObserversSnapshot)
public class NSKeyValueSharedObserversSnapshot: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSKeyValueSharedObserversSnapshot.init") }
}

@objc(NSXMLParser)
public class XMLParser: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("XMLParser.init") }
}

@objc(NSURLConnection)
public class NSURLConnection: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("NSURLConnection.init") }
}

@objc(NSMachPort)
public class NSMachPort: Port {
    private init(unavailable: Void) { nashiUnimplemented("NSMachPort.init") }
}

@objc(NSMessagePort)
public class MessagePort: Port {
    private init(unavailable: Void) { nashiUnimplemented("MessagePort.init") }
}

@objc(NSUnitAcceleration)
public class UnitAcceleration: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitAcceleration.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitAcceleration.init(coder:)") }
}

@objc(NSUnitIlluminance)
public class UnitIlluminance: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitIlluminance.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitIlluminance.init(coder:)") }
}

@objc(NSUnitElectricCharge)
public class UnitElectricCharge: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitElectricCharge.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitElectricCharge.init(coder:)") }
}

@objc(NSUnitElectricCurrent)
public class UnitElectricCurrent: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitElectricCurrent.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitElectricCurrent.init(coder:)") }
}

@objc(NSUnitElectricPotentialDifference)
public class UnitElectricPotentialDifference: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitElectricPotentialDifference.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitElectricPotentialDifference.init(coder:)") }
}

@objc(NSUnitElectricResistance)
public class UnitElectricResistance: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitElectricResistance.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitElectricResistance.init(coder:)") }
}

@objc(NSUnitConcentrationMass)
public class UnitConcentrationMass: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitConcentrationMass.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitConcentrationMass.init(coder:)") }
}

@objc(NSUnitDispersion)
public class UnitDispersion: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitDispersion.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitDispersion.init(coder:)") }
}

@objc(NSUnitFuelEfficiency)
public class UnitFuelEfficiency: Dimension, @unchecked Sendable {
    private init(unavailable: Void) { nashiUnimplemented("UnitFuelEfficiency.init") }
    public required init?(coder: NSCoder) { nashiUnimplemented("UnitFuelEfficiency.init(coder:)") }
}

public class NSProxy {
    private init(unavailable: Void) { nashiUnimplemented("NSProxy.init") }
}

public enum InflectionRule {}
public struct Morphology {
    public struct Pronoun {}
}
public struct PredicateCodableConfiguration {}
public protocol PredicateCodableKeyPathProviding {}

extension URL {
    public struct FormatStyle {}
}

// This obsolete name is documented in the TypeIndex inventory, and its runtime
// observation establishes its presence. The original Swift compile use failed.
// Keep the exported runtime declaration unavailable to Swift until a public Swift form
// is established (docs/spec/Foundation/TypeIndex.md, "Not probed").
@available(*, unavailable)
@_cdecl("NSRealMemoryAvailable")
public func NSRealMemoryAvailable() -> Int {
    nashiUnimplemented("NSRealMemoryAvailable")
}
