// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/AVFAudio/AVAudioSession.md.
@_exported import Foundation
internal import NashiRuntime

public typealias AVAudioInteger = Int

@objc(AVAudioSession)
public class AVAudioSession: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public class var availableInputsChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.availableInputsChangeNotification")
    }

    public class var interruptionNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.interruptionNotification")
    }

    public class var mediaServicesWereLostNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.mediaServicesWereLostNotification")
    }

    public class var mediaServicesWereResetNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.mediaServicesWereResetNotification")
    }

    public class var microphoneInjectionCapabilitiesChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.microphoneInjectionCapabilitiesChangeNotification")
    }

    public class var muteStateKey: String {
        nashiUnimplemented("AVAudioSession.muteStateKey")
    }

    public class var outputMuteStateChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.outputMuteStateChangeNotification")
    }

    public class var renderingCapabilitiesChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.renderingCapabilitiesChangeNotification")
    }

    public class var renderingModeChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.renderingModeChangeNotification")
    }

    public class var routeChangeNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.routeChangeNotification")
    }

    public class var silenceSecondaryAudioHintNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.silenceSecondaryAudioHintNotification")
    }

    public class var spatialPlaybackCapabilitiesChangedNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.spatialPlaybackCapabilitiesChangedNotification")
    }

    public class var userIntentToUnmuteOutputNotification: NSNotification.Name {
        nashiUnimplemented("AVAudioSession.userIntentToUnmuteOutputNotification")
    }

    public var allowHapticsAndSystemSoundsDuringRecording: Bool {
        nashiUnimplemented("AVAudioSession.allowHapticsAndSystemSoundsDuringRecording")
    }

    public var availableCategories: [AVAudioSession.Category] {
        nashiUnimplemented("AVAudioSession.availableCategories")
    }

    public var availableInputs: [AVAudioSessionPortDescription]? {
        nashiUnimplemented("AVAudioSession.availableInputs")
    }

    public var availableModes: [AVAudioSession.Mode] {
        nashiUnimplemented("AVAudioSession.availableModes")
    }

    public var category: AVAudioSession.Category {
        nashiUnimplemented("AVAudioSession.category")
    }

    public var categoryOptions: AVAudioSession.CategoryOptions {
        nashiUnimplemented("AVAudioSession.categoryOptions")
    }

    public var currentRoute: AVAudioSessionRouteDescription {
        nashiUnimplemented("AVAudioSession.currentRoute")
    }

    public var inputDataSource: AVAudioSessionDataSourceDescription? {
        nashiUnimplemented("AVAudioSession.inputDataSource")
    }

    public var inputDataSources: [AVAudioSessionDataSourceDescription]? {
        nashiUnimplemented("AVAudioSession.inputDataSources")
    }

    public var inputGain: Float {
        nashiUnimplemented("AVAudioSession.inputGain")
    }

    public var inputLatency: TimeInterval {
        nashiUnimplemented("AVAudioSession.inputLatency")
    }

    public var inputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.inputNumberOfChannels")
    }

    public var inputOrientation: AVAudioSession.StereoOrientation {
        nashiUnimplemented("AVAudioSession.inputOrientation")
    }

    public var ioBufferDuration: TimeInterval {
        nashiUnimplemented("AVAudioSession.ioBufferDuration")
    }

    public var isEchoCancelledInputAvailable: Bool {
        nashiUnimplemented("AVAudioSession.isEchoCancelledInputAvailable")
    }

    public var isEchoCancelledInputEnabled: Bool {
        nashiUnimplemented("AVAudioSession.isEchoCancelledInputEnabled")
    }

    public var isInputAvailable: Bool {
        nashiUnimplemented("AVAudioSession.isInputAvailable")
    }

    public var isInputGainSettable: Bool {
        nashiUnimplemented("AVAudioSession.isInputGainSettable")
    }

    public var isMicrophoneInjectionAvailable: Bool {
        nashiUnimplemented("AVAudioSession.isMicrophoneInjectionAvailable")
    }

    public var isOtherAudioPlaying: Bool {
        nashiUnimplemented("AVAudioSession.isOtherAudioPlaying")
    }

    public var isOutputMuted: Bool {
        nashiUnimplemented("AVAudioSession.isOutputMuted")
    }

    public var maximumInputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.maximumInputNumberOfChannels")
    }

    public var maximumOutputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.maximumOutputNumberOfChannels")
    }

    public var mode: AVAudioSession.Mode {
        nashiUnimplemented("AVAudioSession.mode")
    }

    public var outputDataSource: AVAudioSessionDataSourceDescription? {
        nashiUnimplemented("AVAudioSession.outputDataSource")
    }

    public var outputDataSources: [AVAudioSessionDataSourceDescription]? {
        nashiUnimplemented("AVAudioSession.outputDataSources")
    }

    public var outputLatency: TimeInterval {
        nashiUnimplemented("AVAudioSession.outputLatency")
    }

    public var outputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.outputNumberOfChannels")
    }

    public var outputVolume: Float {
        nashiUnimplemented("AVAudioSession.outputVolume")
    }

    public var preferredIOBufferDuration: TimeInterval {
        nashiUnimplemented("AVAudioSession.preferredIOBufferDuration")
    }

    public var preferredInput: AVAudioSessionPortDescription? {
        nashiUnimplemented("AVAudioSession.preferredInput")
    }

    public var preferredInputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.preferredInputNumberOfChannels")
    }

    public var preferredInputOrientation: AVAudioSession.StereoOrientation {
        nashiUnimplemented("AVAudioSession.preferredInputOrientation")
    }

    public var preferredMicrophoneInjectionMode: AVAudioSession.MicrophoneInjectionMode {
        nashiUnimplemented("AVAudioSession.preferredMicrophoneInjectionMode")
    }

    public var preferredOutputNumberOfChannels: Int {
        nashiUnimplemented("AVAudioSession.preferredOutputNumberOfChannels")
    }

    public var preferredSampleRate: Double {
        nashiUnimplemented("AVAudioSession.preferredSampleRate")
    }

    public var prefersEchoCancelledInput: Bool {
        nashiUnimplemented("AVAudioSession.prefersEchoCancelledInput")
    }

    public var prefersInterruptionOnRouteDisconnect: Bool {
        nashiUnimplemented("AVAudioSession.prefersInterruptionOnRouteDisconnect")
    }

    public var prefersNoInterruptionsFromSystemAlerts: Bool {
        nashiUnimplemented("AVAudioSession.prefersNoInterruptionsFromSystemAlerts")
    }

    public var promptStyle: AVAudioSession.PromptStyle {
        nashiUnimplemented("AVAudioSession.promptStyle")
    }

    public var recordPermission: AVAudioSession.RecordPermission {
        nashiUnimplemented("AVAudioSession.recordPermission")
    }

    public var renderingMode: AVAudioSession.RenderingMode {
        nashiUnimplemented("AVAudioSession.renderingMode")
    }

    public var routeSharingPolicy: AVAudioSession.RouteSharingPolicy {
        nashiUnimplemented("AVAudioSession.routeSharingPolicy")
    }

    public var sampleRate: Double {
        nashiUnimplemented("AVAudioSession.sampleRate")
    }

    public var secondaryAudioShouldBeSilencedHint: Bool {
        nashiUnimplemented("AVAudioSession.secondaryAudioShouldBeSilencedHint")
    }

    public var supportedOutputChannelLayouts: [AVAudioChannelLayout] {
        nashiUnimplemented("AVAudioSession.supportedOutputChannelLayouts")
    }

    public var supportsMultichannelContent: Bool {
        nashiUnimplemented("AVAudioSession.supportsMultichannelContent")
    }

    public class func sharedInstance() -> AVAudioSession {
        nashiUnimplemented("AVAudioSession.sharedInstance()")
    }

    public func overrideOutputAudioPort(_ portOverride: AVAudioSession.PortOverride) throws {
        nashiUnimplemented("AVAudioSession.overrideOutputAudioPort(_:)")
    }

    public func prepareRouteSelectionForPlayback() async -> (Bool, AVAudioSession.RouteSelection) {
        nashiUnimplemented("AVAudioSession.prepareRouteSelectionForPlayback()")
    }

    public func prepareRouteSelectionForPlayback(completionHandler: @escaping @Sendable (Bool, AVAudioSession.RouteSelection) -> Void) {
        nashiUnimplemented("AVAudioSession.prepareRouteSelectionForPlayback(completionHandler:)")
    }

    public func requestRecordPermission(_ response: @escaping (Bool) -> Void) {
        nashiUnimplemented("AVAudioSession.requestRecordPermission(_:)")
    }

    public func setActive(_ active: Bool, options: AVAudioSession.SetActiveOptions = []) throws {
        nashiUnimplemented("AVAudioSession.setActive(_:options:)")
    }

    public func setAggregatedIOPreference(_ inIOType: AVAudioSession.IOType) throws {
        nashiUnimplemented("AVAudioSession.setAggregatedIOPreference(_:)")
    }

    public func setAllowHapticsAndSystemSoundsDuringRecording(_ inValue: Bool) throws {
        nashiUnimplemented("AVAudioSession.setAllowHapticsAndSystemSoundsDuringRecording(_:)")
    }

    public func setCategory(_ category: AVAudioSession.Category) throws {
        nashiUnimplemented("AVAudioSession.setCategory(_:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, mode: AVAudioSession.Mode, options: AVAudioSession.CategoryOptions = []) throws {
        nashiUnimplemented("AVAudioSession.setCategory(_:mode:options:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, mode: AVAudioSession.Mode, policy: AVAudioSession.RouteSharingPolicy, options: AVAudioSession.CategoryOptions = []) throws {
        nashiUnimplemented("AVAudioSession.setCategory(_:mode:policy:options:)")
    }

    public func setCategory(_ category: AVAudioSession.Category, options: AVAudioSession.CategoryOptions = []) throws {
        nashiUnimplemented("AVAudioSession.setCategory(_:options:)")
    }

    public func setInputDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        nashiUnimplemented("AVAudioSession.setInputDataSource(_:)")
    }

    public func setInputGain(_ gain: Float) throws {
        nashiUnimplemented("AVAudioSession.setInputGain(_:)")
    }

    public func setMode(_ mode: AVAudioSession.Mode) throws {
        nashiUnimplemented("AVAudioSession.setMode(_:)")
    }

    public func setOutputDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        nashiUnimplemented("AVAudioSession.setOutputDataSource(_:)")
    }

    public func setOutputMuted(_ muted: Bool) throws {
        nashiUnimplemented("AVAudioSession.setOutputMuted(_:)")
    }

    public func setPreferredIOBufferDuration(_ duration: TimeInterval) throws {
        nashiUnimplemented("AVAudioSession.setPreferredIOBufferDuration(_:)")
    }

    public func setPreferredInput(_ inPort: AVAudioSessionPortDescription?) throws {
        nashiUnimplemented("AVAudioSession.setPreferredInput(_:)")
    }

    public func setPreferredInputNumberOfChannels(_ count: Int) throws {
        nashiUnimplemented("AVAudioSession.setPreferredInputNumberOfChannels(_:)")
    }

    public func setPreferredInputOrientation(_ orientation: AVAudioSession.StereoOrientation) throws {
        nashiUnimplemented("AVAudioSession.setPreferredInputOrientation(_:)")
    }

    public func setPreferredMicrophoneInjectionMode(_ inValue: AVAudioSession.MicrophoneInjectionMode) throws {
        nashiUnimplemented("AVAudioSession.setPreferredMicrophoneInjectionMode(_:)")
    }

    public func setPreferredOutputNumberOfChannels(_ count: Int) throws {
        nashiUnimplemented("AVAudioSession.setPreferredOutputNumberOfChannels(_:)")
    }

    public func setPreferredSampleRate(_ sampleRate: Double) throws {
        nashiUnimplemented("AVAudioSession.setPreferredSampleRate(_:)")
    }

    public func setPrefersEchoCancelledInput(_ value: Bool) throws {
        nashiUnimplemented("AVAudioSession.setPrefersEchoCancelledInput(_:)")
    }

    public func setPrefersInterruptionOnRouteDisconnect(_ inValue: Bool) throws {
        nashiUnimplemented("AVAudioSession.setPrefersInterruptionOnRouteDisconnect(_:)")
    }

    public func setPrefersNoInterruptionsFromSystemAlerts(_ inValue: Bool) throws {
        nashiUnimplemented("AVAudioSession.setPrefersNoInterruptionsFromSystemAlerts(_:)")
    }

    public func setSupportsMultichannelContent(_ inValue: Bool) throws {
        nashiUnimplemented("AVAudioSession.setSupportsMultichannelContent(_:)")
    }
}

public struct AVAudioSessionActivationOptions: OptionSet, BitwiseCopyable, Sendable {

    public init(rawValue: UInt) {
        nashiUnimplemented("AVAudioSessionActivationOptions.init(rawValue:)")
    }

    public var rawValue: UInt {
        nashiUnimplemented("AVAudioSessionActivationOptions.rawValue")
    }
}

@objc(AVAudioSessionCapability)
public class AVAudioSessionCapability: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var isEnabled: Bool {
        nashiUnimplemented("AVAudioSessionCapability.isEnabled")
    }

    public var isSupported: Bool {
        nashiUnimplemented("AVAudioSessionCapability.isSupported")
    }
}

@objc(AVAudioSessionChannelDescription)
public class AVAudioSessionChannelDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var channelLabel: AudioChannelLabel {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelLabel")
    }

    public var channelName: String {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelName")
    }

    public var channelNumber: Int {
        nashiUnimplemented("AVAudioSessionChannelDescription.channelNumber")
    }

    public var owningPortUID: String {
        nashiUnimplemented("AVAudioSessionChannelDescription.owningPortUID")
    }
}

@objc(AVAudioSessionDataSourceDescription)
public class AVAudioSessionDataSourceDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var dataSourceID: NSNumber {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.dataSourceID")
    }

    public var dataSourceName: String {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.dataSourceName")
    }

    public var location: AVAudioSession.Location? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.location")
    }

    public var orientation: AVAudioSession.Orientation? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.orientation")
    }

    public var preferredPolarPattern: AVAudioSession.PolarPattern? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.preferredPolarPattern")
    }

    public var selectedPolarPattern: AVAudioSession.PolarPattern? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.selectedPolarPattern")
    }

    public var supportedPolarPatterns: [AVAudioSession.PolarPattern]? {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.supportedPolarPatterns")
    }

    public func setPreferredPolarPattern(_ pattern: AVAudioSession.PolarPattern?) throws {
        nashiUnimplemented("AVAudioSessionDataSourceDescription.setPreferredPolarPattern(_:)")
    }
}

public struct AVAudioSessionDeactivationOptions: OptionSet, BitwiseCopyable, Sendable {

    public init(rawValue: UInt) {
        nashiUnimplemented("AVAudioSessionDeactivationOptions.init(rawValue:)")
    }

    public var rawValue: UInt {
        nashiUnimplemented("AVAudioSessionDeactivationOptions.rawValue")
    }
}

@objc(AVAudioSessionPortDescription)
public class AVAudioSessionPortDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var bluetoothMicrophoneExtension: AVAudioSessionPortExtensionBluetoothMicrophone? {
        nashiUnimplemented("AVAudioSessionPortDescription.bluetoothMicrophoneExtension")
    }

    public var channels: [AVAudioSessionChannelDescription]? {
        nashiUnimplemented("AVAudioSessionPortDescription.channels")
    }

    public var dataSources: [AVAudioSessionDataSourceDescription]? {
        nashiUnimplemented("AVAudioSessionPortDescription.dataSources")
    }

    public var hasHardwareVoiceCallProcessing: Bool {
        nashiUnimplemented("AVAudioSessionPortDescription.hasHardwareVoiceCallProcessing")
    }

    public var isSpatialAudioEnabled: Bool {
        nashiUnimplemented("AVAudioSessionPortDescription.isSpatialAudioEnabled")
    }

    public var portName: String {
        nashiUnimplemented("AVAudioSessionPortDescription.portName")
    }

    public var portType: AVAudioSession.Port {
        nashiUnimplemented("AVAudioSessionPortDescription.portType")
    }

    public var preferredDataSource: AVAudioSessionDataSourceDescription? {
        nashiUnimplemented("AVAudioSessionPortDescription.preferredDataSource")
    }

    public var selectedDataSource: AVAudioSessionDataSourceDescription? {
        nashiUnimplemented("AVAudioSessionPortDescription.selectedDataSource")
    }

    public var uid: String {
        nashiUnimplemented("AVAudioSessionPortDescription.uid")
    }

    public func setPreferredDataSource(_ dataSource: AVAudioSessionDataSourceDescription?) throws {
        nashiUnimplemented("AVAudioSessionPortDescription.setPreferredDataSource(_:)")
    }
}

@objc(AVAudioSessionPortExtensionBluetoothMicrophone)
public class AVAudioSessionPortExtensionBluetoothMicrophone: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var farFieldCapture: AVAudioSessionCapability {
        nashiUnimplemented("AVAudioSessionPortExtensionBluetoothMicrophone.farFieldCapture")
    }

    public var highQualityRecording: AVAudioSessionCapability {
        nashiUnimplemented("AVAudioSessionPortExtensionBluetoothMicrophone.highQualityRecording")
    }
}

@objc(AVAudioSessionRouteDescription)
public class AVAudioSessionRouteDescription: NSObject, @unchecked Sendable {
    private init(fresh: Void) { super.init() }

    public var inputs: [AVAudioSessionPortDescription] {
        nashiUnimplemented("AVAudioSessionRouteDescription.inputs")
    }

    public var outputs: [AVAudioSessionPortDescription] {
        nashiUnimplemented("AVAudioSessionRouteDescription.outputs")
    }
}

public typealias AudioChannelLabel = UInt32

extension AVAudioSession {
    public struct Category: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.Category.init(rawValue:)")
        }

        public static var ambient: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.ambient")
        }

        public static var audioProcessing: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.audioProcessing")
        }

        public static var multiRoute: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.multiRoute")
        }

        public static var playAndRecord: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.playAndRecord")
        }

        public static var playback: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.playback")
        }

        public static var record: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.record")
        }

        public static var soloAmbient: AVAudioSession.Category {
            nashiUnimplemented("AVAudioSession.Category.soloAmbient")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.Category.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct CategoryOptions: OptionSet, BitwiseCopyable, Sendable {

        public init(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.CategoryOptions.init(rawValue:)")
        }

        public static var allowAirPlay: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.allowAirPlay")
        }

        public static var allowBluetooth: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.allowBluetooth")
        }

        public static var allowBluetoothA2DP: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.allowBluetoothA2DP")
        }

        public static var allowBluetoothHFP: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.allowBluetoothHFP")
        }

        public static var bluetoothHighQualityRecording: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.bluetoothHighQualityRecording")
        }

        public static var defaultToSpeaker: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.defaultToSpeaker")
        }

        public static var duckOthers: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.duckOthers")
        }

        public static var farFieldInput: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.farFieldInput")
        }

        public static var interruptSpokenAudioAndMixWithOthers: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.interruptSpokenAudioAndMixWithOthers")
        }

        public static var mixWithOthers: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.mixWithOthers")
        }

        public static var overrideMutedMicrophoneInterruption: AVAudioSession.CategoryOptions {
            nashiUnimplemented("AVAudioSession.CategoryOptions.overrideMutedMicrophoneInterruption")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.CategoryOptions.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum ErrorCode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case badParam
        case cannotInterruptOthers
        case cannotStartPlaying
        case cannotStartRecording
        case expiredSession
        case incompatibleCategory
        case insufficientPriority
        case isBusy
        case mediaServicesFailed
        case missingEntitlement
        case none
        case resourceNotAvailable
        case sessionNotActive
        case siriIsRecording
        case unspecified

        public init?(rawValue: AVAudioInteger) {
            nashiUnimplemented("AVAudioSession.ErrorCode.init(rawValue:)")
        }

        public var rawValue: AVAudioInteger {
            nashiUnimplemented("AVAudioSession.ErrorCode.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum IOType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case aggregated
        case notSpecified

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.IOType.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.IOType.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct InterruptionOptions: OptionSet, BitwiseCopyable, Sendable {

        public init(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.InterruptionOptions.init(rawValue:)")
        }

        public static var shouldResume: AVAudioSession.InterruptionOptions {
            nashiUnimplemented("AVAudioSession.InterruptionOptions.shouldResume")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.InterruptionOptions.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum InterruptionReason: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case appWasSuspended
        case builtInMicMuted
        case `default`
        case routeDisconnected

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.InterruptionReason.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.InterruptionReason.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum InterruptionType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case began
        case ended

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.InterruptionType.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.InterruptionType.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct Location: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.Location.init(rawValue:)")
        }

        public static var lower: AVAudioSession.Location {
            nashiUnimplemented("AVAudioSession.Location.lower")
        }

        public static var upper: AVAudioSession.Location {
            nashiUnimplemented("AVAudioSession.Location.upper")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.Location.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum MicrophoneInjectionMode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case none
        case spokenAudio

        public init?(rawValue: Int) {
            nashiUnimplemented("AVAudioSession.MicrophoneInjectionMode.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("AVAudioSession.MicrophoneInjectionMode.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct Mode: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.Mode.init(rawValue:)")
        }

        public static var `default`: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.default")
        }

        public static var dualRoute: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.dualRoute")
        }

        public static var gameChat: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.gameChat")
        }

        public static var measurement: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.measurement")
        }

        public static var moviePlayback: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.moviePlayback")
        }

        public static var shortFormVideo: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.shortFormVideo")
        }

        public static var spokenAudio: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.spokenAudio")
        }

        public static var videoChat: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.videoChat")
        }

        public static var videoRecording: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.videoRecording")
        }

        public static var voiceChat: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.voiceChat")
        }

        public static var voicePrompt: AVAudioSession.Mode {
            nashiUnimplemented("AVAudioSession.Mode.voicePrompt")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.Mode.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct Orientation: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.Orientation.init(rawValue:)")
        }

        public static var back: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.back")
        }

        public static var bottom: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.bottom")
        }

        public static var front: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.front")
        }

        public static var left: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.left")
        }

        public static var right: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.right")
        }

        public static var top: AVAudioSession.Orientation {
            nashiUnimplemented("AVAudioSession.Orientation.top")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.Orientation.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct PolarPattern: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.PolarPattern.init(rawValue:)")
        }

        public static var cardioid: AVAudioSession.PolarPattern {
            nashiUnimplemented("AVAudioSession.PolarPattern.cardioid")
        }

        public static var omnidirectional: AVAudioSession.PolarPattern {
            nashiUnimplemented("AVAudioSession.PolarPattern.omnidirectional")
        }

        public static var stereo: AVAudioSession.PolarPattern {
            nashiUnimplemented("AVAudioSession.PolarPattern.stereo")
        }

        public static var subcardioid: AVAudioSession.PolarPattern {
            nashiUnimplemented("AVAudioSession.PolarPattern.subcardioid")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.PolarPattern.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct Port: RawRepresentable, Hashable, Sendable {

        public init(rawValue: String) {
            nashiUnimplemented("AVAudioSession.Port.init(rawValue:)")
        }

        public static var AVB: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.AVB")
        }

        public static var HDMI: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.HDMI")
        }

        public static var PCI: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.PCI")
        }

        public static var airPlay: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.airPlay")
        }

        public static var bluetoothA2DP: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.bluetoothA2DP")
        }

        public static var bluetoothHFP: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.bluetoothHFP")
        }

        public static var bluetoothLE: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.bluetoothLE")
        }

        public static var builtInMic: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.builtInMic")
        }

        public static var builtInReceiver: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.builtInReceiver")
        }

        public static var builtInSpeaker: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.builtInSpeaker")
        }

        public static var carAudio: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.carAudio")
        }

        public static var continuityMicrophone: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.continuityMicrophone")
        }

        public static var displayPort: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.displayPort")
        }

        public static var fireWire: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.fireWire")
        }

        public static var headphones: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.headphones")
        }

        public static var headsetMic: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.headsetMic")
        }

        public static var lineIn: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.lineIn")
        }

        public static var lineOut: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.lineOut")
        }

        public static var thunderbolt: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.thunderbolt")
        }

        public static var usbAudio: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.usbAudio")
        }

        public static var virtual: AVAudioSession.Port {
            nashiUnimplemented("AVAudioSession.Port.virtual")
        }

        public var rawValue: String {
            nashiUnimplemented("AVAudioSession.Port.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum PortOverride: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case none
        case speaker

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.PortOverride.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.PortOverride.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum PromptStyle: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case none
        case normal
        case short

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.PromptStyle.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.PromptStyle.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum RecordPermission: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case denied
        case granted
        case undetermined

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.RecordPermission.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.RecordPermission.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum RenderingMode: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case dolbyAtmos
        case dolbyAudio
        case monoStereo
        case notApplicable
        case spatialAudio
        case surround

        public init?(rawValue: Int) {
            nashiUnimplemented("AVAudioSession.RenderingMode.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("AVAudioSession.RenderingMode.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum RouteChangeReason: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case categoryChange
        case newDeviceAvailable
        case noSuitableRouteForCategory
        case oldDeviceUnavailable
        case override
        case routeConfigurationChange
        case unknown
        case wakeFromSleep

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.RouteChangeReason.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.RouteChangeReason.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum RouteSelection: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case external
        case local
        case none

        public init?(rawValue: Int) {
            nashiUnimplemented("AVAudioSession.RouteSelection.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("AVAudioSession.RouteSelection.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum RouteSharingPolicy: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case `default`
        case independent
        case longFormAudio
        case longFormVideo

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.RouteSharingPolicy.init(rawValue:)")
        }

        public static var longForm: AVAudioSession.RouteSharingPolicy {
            nashiUnimplemented("AVAudioSession.RouteSharingPolicy.longForm")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.RouteSharingPolicy.rawValue")
        }
    }
}

extension AVAudioSession {
    public struct SetActiveOptions: OptionSet, BitwiseCopyable, Sendable {

        public init(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.SetActiveOptions.init(rawValue:)")
        }

        public static var notifyOthersOnDeactivation: AVAudioSession.SetActiveOptions {
            nashiUnimplemented("AVAudioSession.SetActiveOptions.notifyOthersOnDeactivation")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.SetActiveOptions.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum SilenceSecondaryAudioHintType: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case begin
        case end

        public init?(rawValue: UInt) {
            nashiUnimplemented("AVAudioSession.SilenceSecondaryAudioHintType.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("AVAudioSession.SilenceSecondaryAudioHintType.rawValue")
        }
    }
}

extension AVAudioSession {
    public enum StereoOrientation: RawRepresentable, Hashable, BitwiseCopyable, Sendable {
        case landscapeLeft
        case landscapeRight
        case none
        case portrait
        case portraitUpsideDown

        public init?(rawValue: Int) {
            nashiUnimplemented("AVAudioSession.StereoOrientation.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("AVAudioSession.StereoOrientation.rawValue")
        }
    }
}

public var AVAudioSessionInterruptionFlags_ShouldResume: Int {
    nashiUnimplemented("AVAudioSessionInterruptionFlags_ShouldResume")
}

public var AVAudioSessionInterruptionOptionKey: String {
    nashiUnimplemented("AVAudioSessionInterruptionOptionKey")
}

public var AVAudioSessionInterruptionReasonKey: String {
    nashiUnimplemented("AVAudioSessionInterruptionReasonKey")
}

public var AVAudioSessionInterruptionTypeKey: String {
    nashiUnimplemented("AVAudioSessionInterruptionTypeKey")
}

public var AVAudioSessionInterruptionWasSuspendedKey: String {
    nashiUnimplemented("AVAudioSessionInterruptionWasSuspendedKey")
}

public var AVAudioSessionMicrophoneInjectionIsAvailableKey: String {
    nashiUnimplemented("AVAudioSessionMicrophoneInjectionIsAvailableKey")
}

public var AVAudioSessionRenderingModeNewRenderingModeKey: String {
    nashiUnimplemented("AVAudioSessionRenderingModeNewRenderingModeKey")
}

public var AVAudioSessionRouteChangePreviousRouteKey: String {
    nashiUnimplemented("AVAudioSessionRouteChangePreviousRouteKey")
}

public var AVAudioSessionRouteChangeReasonKey: String {
    nashiUnimplemented("AVAudioSessionRouteChangeReasonKey")
}

public var AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation: Int {
    nashiUnimplemented("AVAudioSessionSetActiveFlags_NotifyOthersOnDeactivation")
}

public var AVAudioSessionSilenceSecondaryAudioHintTypeKey: String {
    nashiUnimplemented("AVAudioSessionSilenceSecondaryAudioHintTypeKey")
}

public var AVAudioSessionSpatialAudioEnabledKey: String {
    nashiUnimplemented("AVAudioSessionSpatialAudioEnabledKey")
}
